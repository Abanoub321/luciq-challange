# frozen_string_literal: true

class Chat < ApplicationRecord
  belongs_to :application
  has_many :messages, dependent: :destroy
  
  validates :number, presence: true, numericality: { greater_than: 0 }
  validates :messages_count, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :number, uniqueness: { scope: :application_id }
  
  # Generate UUID before creation
  before_validation :generate_uuid, on: :create
  
  # Scope to find chat by application ID and chat number
  scope :by_application_id_and_number, ->(application_id, number) {
    where(application_id: application_id, number: number)
  }
  
  private
  
  def generate_uuid
    self.id ||= SecureRandom.uuid
  end
end
