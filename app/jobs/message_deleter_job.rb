class MessageDeleterJob < ApplicationJob
  queue_as :default
  def perform(message_id)
    begin
      Message.__elasticsearch__.delete_document(id: message_id)
    rescue Elasticsearch::Transport::Transport::Errors::NotFound
      # OK: was deleted or never created
    rescue => e
      Rails.logger.warn("[ES] Delete error for Message #{message_id}: #{e.class}: #{e.message}")
    end
  end
end

