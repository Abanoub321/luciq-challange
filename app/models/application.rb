# frozen_string_literal: true

class Application < ApplicationRecord
  has_many :chats, dependent: :destroy
  
  validates :name, presence: true, length: { maximum: 255 }
  validates :chats_count, presence: true, numericality: { greater_than_or_equal_to: 0 }
  
  # Generate UUID before creation
  before_validation :generate_uuid, on: :create
  
  private
  
  def generate_uuid
    self.id ||= SecureRandom.uuid
  end
end
