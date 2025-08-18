class Restaurant < ApplicationRecord
  has_many :menus, dependent: :destroy
  
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :address, length: { maximum: 500 }
  validates :phone, length: { maximum: 20 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :active, inclusion: { in: [true, false] }
  
  scope :active, -> { where(active: true) }
  scope :ordered_by_name, -> { order(:name) }
end
