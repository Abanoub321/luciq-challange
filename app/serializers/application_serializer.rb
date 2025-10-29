# frozen_string_literal: true

class ApplicationSerializer < BaseSerializer
  def as_json
    {
      id: object.id,
      name: object.name,
      chats_count: object.chats_count,
      created_at: object.created_at,
      updated_at: object.updated_at
    }
  end
end
