class MessageIndexerJob < ApplicationJob
  queue_as :default
  def perform(message_id)
    message = Message.find_by(id: message_id)
    return unless message
    begin
      message.__elasticsearch__.index_document
    rescue => e
      Rails.logger.warn("[ES] Index error for Message #{message_id}: #{e.class}: #{e.message}")
    end
  end
end

