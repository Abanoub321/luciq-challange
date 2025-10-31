# frozen_string_literal: true

namespace :elasticsearch do
  desc "Create Elasticsearch index for messages"
  task create_index: :environment do
    puts "Creating Elasticsearch index..."
    Message.__elasticsearch__.create_index!(force: true)
    puts "Index created successfully!"
  end

  desc "Import all messages into Elasticsearch"
  task import: :environment do
    puts "Importing all messages into Elasticsearch..."
    Message.import(force: true)
    puts "Import completed!"
  end

  desc "Setup Elasticsearch (create index and import)"
  task setup: [:create_index, :import] do
    puts "Elasticsearch setup completed!"
  end
end

