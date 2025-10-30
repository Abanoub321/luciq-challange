class SyncCountsJob < ApplicationJob
  queue_as :default

  def perform
    Application.find_each do |app|
      # Flush chats_count delta
      delta = REDIS.get(RedisKeys.app_chats_count_delta(app.id)).to_i
      if delta != 0
        Application.where(id: app.id).update_all(["chats_count = chats_count + ?", delta])
        REDIS.set(RedisKeys.app_chats_count_delta(app.id), 0)
      end
      # For each app's chat, flush messages_count delta
      app.chats.find_each do |chat|
        msg_delta_key = RedisKeys.chat_messages_count_delta(app.id, chat.number)
        msg_delta = REDIS.get(msg_delta_key).to_i
        if msg_delta != 0
          Chat.where(id: chat.id).update_all(["messages_count = messages_count + ?", msg_delta])
          REDIS.set(msg_delta_key, 0)
        end
      end
    end
  end
end
