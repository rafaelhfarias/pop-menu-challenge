namespace :import do
  desc "Import restaurant data from JSON file"
  task :restaurants, [:file_path] => :environment do |task, args|
    file_path = args[:file_path]
    
    unless file_path && File.exist?(file_path)
      puts "Usage: rails import:restaurants[path/to/file.json]"
      puts "Please provide a valid JSON file path"
      exit 1
    end

    begin
      json_data = JSON.parse(File.read(file_path))
      import_service = JsonImportService.new(json_data)
      result = import_service.import

      puts "\n=== Import Results ==="
      puts "Success: #{result[:success]}"
      puts "Total processed: #{result[:summary][:total_processed]}"
      puts "Success count: #{result[:summary][:success_count]}"
      puts "Error count: #{result[:summary][:error_count]}"
      
      puts "\n=== Logs ==="
      result[:logs].each { |log| puts log }
      
      if result[:success]
        puts "\nImport completed successfully!"
      else
        puts "\nImport completed with errors!"
        exit 1
      end
    rescue JSON::ParserError => e
      puts "Invalid JSON format: #{e.message}"
      exit 1
    rescue StandardError => e
      puts "Import failed: #{e.message}"
      exit 1
    end
  end
end
