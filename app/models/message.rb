# frozen_string_literal: true

class Message < ApplicationRecord
  belongs_to :chat
  has_one :application, through: :chat
  
  validates :number, presence: true, numericality: { greater_than: 0 }
  validates :body, presence: true
  validates :number, uniqueness: { scope: :chat_id }
  
  # Generate UUID before creation
  before_validation :generate_uuid, on: :create
  
  # Scope to find messages by application ID, chat number, and message number
  scope :by_application_id_chat_and_number, ->(application_id, chat_number, message_number) {
    joins(:chat)
      .where(chats: { application_id: application_id, number: chat_number })
      .where(number: message_number)
  }
  
  # Scope to find all messages in a specific chat
  scope :by_application_id_and_chat, ->(application_id, chat_number) {
    joins(:chat)
      .where(chats: { application_id: application_id, number: chat_number })
  }
  
  private
  
  def generate_uuid
    self.id ||= SecureRandom.uuid
  end
end
