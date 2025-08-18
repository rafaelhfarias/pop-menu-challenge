class Api::V1::ImportsController < ApplicationController
  def create
    unless params[:file]
      return render json: { error: 'No file provided' }, status: :bad_request
    end

    begin
      json_data = JSON.parse(params[:file].read)
      import_service = JsonImportService.new(json_data)
      result = import_service.import

      if result[:success]
        render json: result, status: :ok
      else
        render json: result, status: :unprocessable_entity
      end
    rescue JSON::ParserError => e
      render json: { error: 'Invalid JSON format', details: e.message }, status: :bad_request
    rescue StandardError => e
      render json: { error: 'Import failed', details: e.message }, status: :internal_server_error
    end
  end
end
