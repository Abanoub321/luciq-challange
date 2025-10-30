class ReconcileCountsJob < ApplicationJob
  queue_as :default

  def perform
    Application.find_each do |app|
      correct_chats_count = app.chats.count
      if app.chats_count != correct_chats_count
        Application.where(id: app.id).update_all(chats_count: correct_chats_count)
      end
      app.chats.find_each do |chat|
        correct_messages_count = chat.messages.count
        if chat.messages_count != correct_messages_count
          Chat.where(id: chat.id).update_all(messages_count: correct_messages_count)
        end
      end
    end
  end
end
