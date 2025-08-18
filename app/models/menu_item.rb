class MenuItem < ApplicationRecord
  has_many :menu_menu_items, dependent: :destroy
  has_many :menus, through: :menu_menu_items
  
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :description, length: { maximum: 500 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :category, length: { maximum: 50 }
  
  scope :ordered_by_name, -> { order(:name) }
  scope :by_category, ->(category) { where(category: category) }
  scope :price_range, ->(min, max) { where(price: min..max) }
end
