FactoryBot.define do
  factory :menu do
    sequence(:name) { |n| "Menu #{n}" }
    description { Faker::Food.description }
    active { true }
    association :restaurant
  end
end
