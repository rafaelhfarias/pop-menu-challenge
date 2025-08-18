require 'rails_helper'

RSpec.describe "Api::V1::Imports", type: :request do
  describe "POST /imports" do
    context "with valid JSON file" do
      let(:valid_json_data) do
        {
          'restaurants' => [
            {
              'name' => 'Test Restaurant',
              'menus' => [
                {
                  'name' => 'lunch',
                  'menu_items' => [
                    { 'name' => 'Burger', 'price' => 10.0 }
                  ]
                }
              ]
            }
          ]
        }
      end

      it "imports data successfully" do
        file = Tempfile.new(['test', '.json'])
        file.write(valid_json_data.to_json)
        file.rewind

        post "/api/v1/imports", params: { file: Rack::Test::UploadedFile.new(file.path, 'application/json') }

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)['success']).to be true
        expect(Restaurant.count).to eq(1)
        expect(Menu.count).to eq(1)
        expect(MenuItem.count).to eq(1)

        file.close
        file.unlink
      end
    end

    context "without file" do
      it "returns bad request error" do
        post "/api/v1/imports"
        expect(response).to have_http_status(:bad_request)
        expect(JSON.parse(response.body)['error']).to eq('No file provided')
      end
    end

    context "with invalid JSON" do
      it "returns bad request error" do
        file = Tempfile.new(['test', '.json'])
        file.write('invalid json')
        file.rewind

        post "/api/v1/imports", params: { file: Rack::Test::UploadedFile.new(file.path, 'application/json') }

        expect(response).to have_http_status(:bad_request)
        expect(JSON.parse(response.body)['error']).to eq('Invalid JSON format')

        file.close
        file.unlink
      end
    end
  end
end
