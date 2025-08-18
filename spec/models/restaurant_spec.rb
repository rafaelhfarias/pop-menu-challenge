require 'rails_helper'

RSpec.describe Restaurant, type: :model do
  describe 'associations' do
    it { should have_many(:menus).dependent(:destroy) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_length_of(:name).is_at_least(2).is_at_most(100) }
    it { should validate_length_of(:address).is_at_most(500) }
    it { should validate_length_of(:phone).is_at_most(20) }
    it { should validate_inclusion_of(:active).in_array([true, false]) }
    
    context 'email validation' do
      it { should allow_value('test@example.com').for(:email) }
      it { should allow_value('').for(:email) }
      it { should allow_value(nil).for(:email) }
      it { should_not allow_value('invalid-email').for(:email) }
    end
  end

  describe 'scopes' do
    let!(:active_restaurant) { create(:restaurant, active: true) }
    let!(:inactive_restaurant) { create(:restaurant, active: false) }

    describe '.active' do
      it 'returns only active restaurants' do
        expect(Restaurant.active).to include(active_restaurant)
        expect(Restaurant.active).not_to include(inactive_restaurant)
      end
    end

    describe '.ordered_by_name' do
      let!(:restaurant_b) { create(:restaurant, name: 'B Restaurant') }
      let!(:restaurant_a) { create(:restaurant, name: 'A Restaurant') }

      it 'returns restaurants ordered by name' do
        expect(Restaurant.ordered_by_name).to eq([restaurant_a, restaurant_b, active_restaurant, inactive_restaurant])
      end
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:restaurant)).to be_valid
    end
  end
end
