class JsonImportService
  def initialize(json_data)
    @json_data = json_data
    @logs = []
    @success_count = 0
    @error_count = 0
  end

  def import
    return { success: false, errors: ['Invalid JSON data'] } unless valid_json?

    ActiveRecord::Base.transaction do
      @json_data['restaurants'].each do |restaurant_data|
        import_restaurant(restaurant_data)
      end
    end

    {
      success: @error_count.zero?,
      logs: @logs,
      summary: {
        total_processed: @success_count + @error_count,
        success_count: @success_count,
        error_count: @error_count
      }
    }
  rescue StandardError => e
    @logs << "Fatal error: #{e.message}"
    {
      success: false,
      logs: @logs,
      summary: {
        total_processed: @success_count + @error_count,
        success_count: @success_count,
        error_count: @error_count + 1
      }
    }
  end

  private

  def valid_json?
    @json_data.is_a?(Hash) && @json_data['restaurants'].is_a?(Array)
  end

  def import_restaurant(restaurant_data)
    restaurant = find_or_create_restaurant(restaurant_data)
    
    restaurant_data['menus'].each do |menu_data|
      import_menu(restaurant, menu_data)
    end
  end

  def find_or_create_restaurant(restaurant_data)
    restaurant = Restaurant.find_by(name: restaurant_data['name'])
    
    if restaurant
      @logs << "Restaurant '#{restaurant_data['name']}' already exists, updating..."
      restaurant.update!(
        address: restaurant_data['address'] || restaurant.address,
        phone: restaurant_data['phone'] || restaurant.phone,
        email: restaurant_data['email'] || restaurant.email,
        active: true
      )
    else
      @logs << "Creating restaurant '#{restaurant_data['name']}'"
      restaurant = Restaurant.create!(
        name: restaurant_data['name'],
        address: restaurant_data['address'],
        phone: restaurant_data['phone'],
        email: restaurant_data['email'],
        active: true
      )
    end
    
    @success_count += 1
    restaurant
  rescue StandardError => e
    @logs << "Error creating restaurant '#{restaurant_data['name']}': #{e.message}"
    @error_count += 1
    raise e
  end

  def import_menu(restaurant, menu_data)
    menu = restaurant.menus.find_or_create_by(name: menu_data['name']) do |m|
      m.description = "Imported menu: #{menu_data['name']}"
      m.active = true
    end

    @logs << "Processing menu '#{menu_data['name']}' for restaurant '#{restaurant.name}'"
    
    menu_items_data = menu_data['menu_items'] || menu_data['dishes'] || []
    menu_items_data.each do |item_data|
      import_menu_item(menu, item_data)
    end
  rescue StandardError => e
    @logs << "Error processing menu '#{menu_data['name']}': #{e.message}"
    @error_count += 1
    raise e
  end

  def import_menu_item(menu, item_data)
    menu_item = MenuItem.find_or_create_by(name: item_data['name']) do |mi|
      mi.description = item_data['description'] || "Imported item: #{item_data['name']}"
      mi.price = item_data['price']
      mi.category = item_data['category'] || 'Imported'
    end

    unless menu.menu_items.include?(menu_item)
      menu.menu_items << menu_item
      @logs << "Added item '#{item_data['name']}' to menu '#{menu.name}'"
    else
      @logs << "Item '#{item_data['name']}' already exists in menu '#{menu.name}'"
    end

    @success_count += 1
  rescue StandardError => e
    @logs << "Error processing menu item '#{item_data['name']}': #{e.message}"
    @error_count += 1
  end
end
