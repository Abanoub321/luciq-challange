# frozen_string_literal: true

class PersistMessageJob < ApplicationJob
  queue_as :default

  # Persist a message in the given application's chat with assigned number
  # Params:
  # - application_id: UUID of the application
  # - chat_number: Integer chat number within the application
  # - message_number: Integer assigned via Redis
  # - body: String message body
  def perform(application_id:, chat_number:, message_number:, body:)
    chat = Chat.find_by(application_id: application_id, number: chat_number)

    # If chat hasn't been persisted yet (race), create it to avoid losing the message
    unless chat
      application = Application.find(application_id)
      chat = application.chats.find_or_create_by!(number: chat_number)
    end

    message = chat.messages.find_or_initialize_by(number: message_number)
    return if message.persisted?

    message.body = body

    begin
      message.save!
    rescue ActiveRecord::RecordNotUnique
      # Another worker/request won the race; the record exists now
      chat.messages.find_by!(number: message_number)
    end
  end
end


