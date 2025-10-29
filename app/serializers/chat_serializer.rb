# frozen_string_literal: true

class ChatSerializer < BaseSerializer
  def as_json
    {
      id: object.id,
      number: object.number,
      messages_count: object.messages_count,
      created_at: object.created_at,
      updated_at: object.updated_at
    }
  end
end
