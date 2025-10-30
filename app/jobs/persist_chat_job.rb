# frozen_string_literal: true

class PersistChatJob < ApplicationJob
  queue_as :default

  # Persist a chat for the given application with the assigned number
  # Params:
  # - application_id: UUID of the application
  # - chat_number: Integer assigned via Redis
  def perform(application_id:, chat_number:)
    application = Application.find(application_id)

    # Ensure chat exists; rely on unique index (application_id, number)
    chat = application.chats.find_or_initialize_by(number: chat_number)
    return if chat.persisted?

    begin
      chat.save!
    rescue ActiveRecord::RecordNotUnique
      # Another worker/request won the race; the record exists now
      # Fetch to ensure persisted state
      application.chats.find_by!(number: chat_number)
    end
  end
end


