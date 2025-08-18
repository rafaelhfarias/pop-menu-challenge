FactoryBot.define do
  factory :restaurant do
    sequence(:name) { |n| "Restaurant #{n}" }
    address { Faker::Address.full_address }
    phone { Faker::PhoneNumber.phone_number }
    email { Faker::Internet.email }
    active { true }
  end
end
