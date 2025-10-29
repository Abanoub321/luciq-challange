# frozen_string_literal: true

module Api
  module V1
    class MessagesController < BaseController
      before_action :set_application
      before_action :set_chat
      before_action :set_message, only: [:show]
      
      # GET /api/v1/applications/:application_id/chats/:chat_id/messages
      def index
        messages = @chat.messages.order(:number)
        render_success(MessageSerializer.serialize_collection(messages))
      end
      
      # POST /api/v1/applications/:application_id/chats/:chat_id/messages
      def create
        idempotency_key = request.headers["Idempotency-Key"]

        # Use Redis atomic counter for message numbering per chat
        next_number = REDIS.incr(
          RedisKeys.chat_message_counter(@application.id, @chat.number)
        )

        payload = { number: next_number }

        stored, existing = Idempotency.ensure!(header_key: idempotency_key, response_payload: payload)
        if !stored && existing
          render_success(existing, status: :accepted)
          return
        end

        # Increment messages count delta in Redis for later sync
        REDIS.incr(RedisKeys.chat_messages_count_delta(@application.id, @chat.number))

        # For now, also persist synchronously to keep behavior until workers are added
        message = @chat.messages.find_or_initialize_by(number: next_number)
        if message.new_record?
          message.body = message_params[:body]
          message.save
        end

        # Store the response for idempotent retries
        Idempotency.store!(header_key: idempotency_key, response_payload: payload)

        render_success(payload, status: :accepted)
      end
      
      # GET /api/v1/applications/:application_id/chats/:chat_id/messages/:id
      def show
        render_success(MessageSerializer.serialize(@message))
      end
      
      # GET /api/v1/applications/:application_id/chats/:chat_id/messages/search?q=...
      def search
        query = params[:q]
        
        if query.blank?
          render_error('Query parameter "q" is required', status: :bad_request)
          return
        end
        
        # For now, we'll do a simple database search
        # Later we'll implement Elasticsearch
        messages = @chat.messages.where("body LIKE ?", "%#{query}%").order(:number)
        
        search_result = SearchResultSerializer.new(
          query: query,
          total: messages.count,
          hits: messages
        )
        
        render_success(search_result.as_json)
      end
      
      private
      
      def set_application
        @application = Application.find(params[:application_id])
      end
      
      def set_chat
        @chat = @application.chats.find(params[:chat_id])
      end
      
      def set_message
        @message = @chat.messages.find(params[:id])
      end
      
      def message_params
        params.require(:message).permit(:body)
      end
    end
  end
end
