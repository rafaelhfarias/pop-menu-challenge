require 'rails_helper'

RSpec.describe JsonImportService, type: :service do
  let(:valid_json_data) do
    {
      'restaurants' => [
        {
          'name' => 'Test Restaurant',
          'address' => '123 Test St',
          'phone' => '555-1234',
          'email' => 'test@example.com',
          'menus' => [
            {
              'name' => 'lunch',
              'menu_items' => [
                { 'name' => 'Burger', 'price' => 10.0 },
                { 'name' => 'Salad', 'price' => 8.0 }
              ]
            }
          ]
        }
      ]
    }
  end

  describe '#import' do
    context 'with valid JSON data' do
      it 'creates restaurant and associated data' do
        service = JsonImportService.new(valid_json_data)
        result = service.import

        expect(result[:success]).to be true
        expect(Restaurant.count).to eq(1)
        expect(Menu.count).to eq(1)
        expect(MenuItem.count).to eq(2)
        
        restaurant = Restaurant.first
        expect(restaurant.name).to eq('Test Restaurant')
        expect(restaurant.menus.count).to eq(1)
        expect(restaurant.menus.first.menu_items.count).to eq(2)
      end

      it 'handles duplicate menu items correctly' do
        json_with_duplicates = {
          'restaurants' => [
            {
              'name' => 'Test Restaurant',
              'menus' => [
                {
                  'name' => 'lunch',
                  'menu_items' => [
                    { 'name' => 'Burger', 'price' => 10.0 },
                    { 'name' => 'Burger', 'price' => 10.0 }
                  ]
                }
              ]
            }
          ]
        }

        service = JsonImportService.new(json_with_duplicates)
        result = service.import

        expect(result[:success]).to be true
        expect(MenuItem.count).to eq(1) # Only one unique item
        expect(MenuItem.first.name).to eq('Burger')
      end

      it 'handles dishes key instead of menu_items' do
        json_with_dishes = {
          'restaurants' => [
            {
              'name' => 'Test Restaurant',
              'menus' => [
                {
                  'name' => 'lunch',
                  'dishes' => [
                    { 'name' => 'Burger', 'price' => 10.0 }
                  ]
                }
              ]
            }
          ]
        }

        service = JsonImportService.new(json_with_dishes)
        result = service.import

        expect(result[:success]).to be true
        expect(MenuItem.count).to eq(1)
        expect(MenuItem.first.name).to eq('Burger')
      end
    end

    context 'with invalid JSON data' do
      it 'returns error for invalid structure' do
        invalid_data = { 'invalid' => 'data' }
        service = JsonImportService.new(invalid_data)
        result = service.import

        expect(result[:success]).to be false
        expect(result[:errors]).to include('Invalid JSON data')
      end

      it 'handles missing restaurants key' do
        invalid_data = { 'other_key' => [] }
        service = JsonImportService.new(invalid_data)
        result = service.import

        expect(result[:success]).to be false
        expect(result[:errors]).to include('Invalid JSON data')
      end
    end

    context 'with existing data' do
      let!(:existing_restaurant) { create(:restaurant, name: 'Test Restaurant') }

      it 'updates existing restaurant' do
        service = JsonImportService.new(valid_json_data)
        result = service.import

        expect(result[:success]).to be true
        expect(Restaurant.count).to eq(1) # Still only one restaurant
        expect(existing_restaurant.reload.menus.count).to eq(1)
      end
    end

    context 'error handling' do
      it 'logs errors and continues processing' do
        json_with_errors = {
          'restaurants' => [
            {
              'name' => 'Valid Restaurant',
              'menus' => [
                {
                  'name' => 'lunch',
                  'menu_items' => [
                    { 'name' => 'Valid Item', 'price' => 10.0 },
                    { 'name' => '', 'price' => -5.0 } # Invalid item
                  ]
                }
              ]
            }
          ]
        }

        service = JsonImportService.new(json_with_errors)
        result = service.import

        expect(result[:success]).to be false
        expect(result[:summary][:error_count]).to be > 0
        expect(result[:logs]).to include(/Error processing menu item/)
      end
    end
  end
end
