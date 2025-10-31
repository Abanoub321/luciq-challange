# frozen_string_literal: true

class Message < ApplicationRecord
  include Elasticsearch::Model
  include Elasticsearch::Model::Callbacks

  belongs_to :chat
  has_one :application, through: :chat
  
  validates :number, presence: true, numericality: { greater_than: 0 }
  validates :body, presence: true
  validates :number, uniqueness: { scope: :chat_id }

  # Ensure UUID primary key for MySQL string id columns
  before_validation :assign_uuid, on: :create

  # Set a custom index name (for multi-environment, include Rails.env)
  index_name "messages_#{Rails.env}"

  # Specify mapping for the index (can be extended for language/tokenizer settings)
  settings index: { number_of_shards: 1 } do
    mappings dynamic: false do
      indexes :id, type: :keyword
      indexes :chat_id, type: :keyword
      indexes :application_id, type: :keyword
      indexes :chat_number, type: :integer
      indexes :number, type: :integer
      indexes :body, type: :text, analyzer: 'standard'
      indexes :created_at, type: :date
    end
  end

  def as_indexed_json(options = {})
    {
      id: id,
      chat_id: chat_id,
      application_id: chat.application_id,
      chat_number: chat.number,
      number: number,
      body: body,
      created_at: created_at
    }
  end

  after_commit :index_document_async, on: [:create, :update]
  after_commit :delete_document_async, on: :destroy

  # Async indexing for better Sidekiq/ActiveJob compatibility
  def index_document_async
    MessageIndexerJob.perform_later(self.id)
  end

  def delete_document_async
    MessageDeleterJob.perform_later(self.id)
  end

  # ES query for application/chat limited search (partial body match)
  def self.search_messages(app_id:, chat_number:, query:, size: 20, from: 0)
    search_definition = {
      query: {
        bool: {
          must: [
            { match: { application_id: app_id } },
            { term: { chat_number: chat_number } },
            { 
              match: { 
                body: { 
                  query: query,
                  operator: 'or',
                  fuzziness: 'AUTO'  # Allows typos and similar words
                }
              }
            }
          ]
        }
      },
      size: size,
      from: from,
      sort: [ { created_at: { order: 'asc' } } ]
    }
    __elasticsearch__.search(search_definition)
  end

  private

  def assign_uuid
    self.id ||= SecureRandom.uuid
  end
end
