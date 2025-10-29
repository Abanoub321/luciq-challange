class RedisKeys
  class << self
    def app_chat_counter(application_id)
      "app:#{application_id}:next_chat_number"
    end

    def chat_message_counter(application_id, chat_number)
      "chat:#{application_id}:#{chat_number}:next_message_number"
    end

    def app_chats_count_delta(application_id)
      "app:#{application_id}:chats_count_delta"
    end

    def chat_messages_count_delta(application_id, chat_number)
      "chat:#{application_id}:#{chat_number}:messages_count_delta"
    end

    def idempotency_key(header_key)
      "idempotency:#{header_key}"
    end
  end
end
