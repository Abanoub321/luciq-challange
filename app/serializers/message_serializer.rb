# frozen_string_literal: true

class MessageSerializer < BaseSerializer
  def as_json
    {
      id: object.id,
      number: object.number,
      body: object.body,
      created_at: object.created_at,
      updated_at: object.updated_at
    }
  end
end
