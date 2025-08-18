# Pop Menu Challenge

A Rails API application for restaurant, menu, and menu item management, developed following professional programming best practices.

## Features

### Level 1: Basic
- Menu and MenuItem models with validations
- CRUD endpoints for menus and menu items
- Comprehensive unit tests

### Level 2: Multiple Menus
- Restaurant model with multiple menus
- MenuItems can be shared across menus
- Prevention of MenuItem name duplication
- Complete RESTful API

### Level 3: JSON Import
- HTTP endpoint for JSON file imports
- Conversion tool to serialize and persist data
- Rake task for command line imports
- Detailed logging and exception handling

## Prerequisites

- Ruby 3.2+
- PostgreSQL
- Docker (optional, for database)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd pop-menu-app
```

2. Install dependencies:
```bash
bundle install
```

3. Configure database:

**Option A: Using Docker (Recommended)**
```bash
docker-compose up -d
```

**Option B: Local PostgreSQL**
- Ensure PostgreSQL is running
- Configure credentials in `config/database.yml`

4. Run migrations:
```bash
rails db:create db:migrate
```

5. Start server:
```bash
rails server
```

The application will be available at `http://localhost:3000`

## API Usage

### Restaurants

```bash
# List restaurants
GET /api/v1/restaurants

# Create restaurant
POST /api/v1/restaurants
{
  "restaurant": {
    "name": "My Restaurant",
    "address": "123 Example St",
    "phone": "555-1234",
    "email": "contact@myrestaurant.com",
    "active": true
  }
}

# Get specific restaurant
GET /api/v1/restaurants/:id

# Update restaurant
PUT /api/v1/restaurants/:id

# Delete restaurant
DELETE /api/v1/restaurants/:id
```

### Menus

```bash
# List menus for a restaurant
GET /api/v1/restaurants/:restaurant_id/menus

# Create menu for a restaurant
POST /api/v1/restaurants/:restaurant_id/menus
{
  "menu": {
    "name": "Lunch",
    "description": "Lunch menu",
    "active": true
  }
}

# Get specific menu
GET /api/v1/menus/:id

# Update menu
PUT /api/v1/menus/:id

# Delete menu
DELETE /api/v1/menus/:id
```

### Menu Items

```bash
# List menu items
GET /api/v1/menus/:menu_id/menu_items

# Create menu item
POST /api/v1/menus/:menu_id/menu_items
{
  "menu_item": {
    "name": "X-Burger",
    "description": "Cheeseburger",
    "price": 15.50,
    "category": "Sandwiches"
  }
}

# Get specific item
GET /api/v1/menu_items/:id

# Update item
PUT /api/v1/menu_items/:id

# Delete item
DELETE /api/v1/menu_items/:id
```

### JSON Import

```bash
# Import data via API
POST /api/v1/imports
# Send JSON file in 'file' field

# Import data via command line
rails "import:restaurants[path/to/file.json]"
```

## Testing

### Run all tests
```bash
bundle exec rspec
```

### Run specific tests
```bash
# Model tests
bundle exec rspec spec/models/

# Service tests
bundle exec rspec spec/services/

# Controller tests
bundle exec rspec spec/controllers/
```

### Test coverage
```bash
# Check coverage
bundle exec rspec --format documentation
```

## Project Structure

```
app/
├── controllers/api/v1/
│   ├── restaurants_controller.rb
│   ├── menus_controller.rb
│   ├── menu_items_controller.rb
│   └── imports_controller.rb
├── models/
│   ├── restaurant.rb
│   ├── menu.rb
│   ├── menu_item.rb
│   └── menu_menu_item.rb
└── services/
    └── json_import_service.rb

spec/
├── factories/
│   ├── restaurants.rb
│   ├── menus.rb
│   └── menu_items.rb
├── models/
│   └── restaurant_spec.rb
└── services/
    └── json_import_service_spec.rb

lib/tasks/
└── import.rake
```

## JSON Import Format

```json
{
  "restaurants": [
    {
      "name": "Restaurant Name",
      "address": "Restaurant Address",
      "phone": "Phone Number",
      "email": "email@example.com",
      "menus": [
        {
          "name": "Menu Name",
          "menu_items": [
            {
              "name": "Item Name",
              "price": 10.50,
              "description": "Item description",
              "category": "Category"
            }
          ]
        }
      ]
    }
  ]
}
```

## Development

### Adding new features
1. Write tests first (TDD)
2. Implement functionality
3. Run tests to ensure they pass
4. Commit following conventional commits

### Conventional Commits
- `feat:` for new features
- `fix:` for bug fixes
- `test:` for test additions
- `docs:` for documentation
- `refactor:` for refactoring

## Technologies Used

- **Ruby on Rails 7.2** - Web framework
- **PostgreSQL** - Database
- **RSpec** - Testing framework
- **FactoryBot** - Test factories
- **Shoulda Matchers** - Test matchers
- **Docker** - Database containerization

## Contributing

1. Fork the project
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License. See the `LICENSE` file for details.
