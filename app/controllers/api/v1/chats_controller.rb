# frozen_string_literal: true

module Api
  module V1
    class ChatsController < BaseController
      before_action :set_application
      before_action :set_chat, only: [:show]
      
      # GET /api/v1/applications/:application_id/chats
      def index
        chats = @application.chats.order(:number)
        render_success(ChatSerializer.serialize_collection(chats))
      end
      
      # POST /api/v1/applications/:application_id/chats
      def create
        idempotency_key = request.headers["Idempotency-Key"]

        # Use Redis atomic counter for chat numbering per application
        next_number = REDIS.incr(RedisKeys.app_chat_counter(@application.id))

        payload = { number: next_number }

        stored, existing = Idempotency.ensure!(header_key: idempotency_key, response_payload: payload)
        if !stored && existing
          render_success(existing, status: :accepted)
          return
        end

        # Increment chats count delta in Redis for later sync
        REDIS.incr(RedisKeys.app_chats_count_delta(@application.id))

        # For now, also persist synchronously to keep behavior until workers are added
        chat = @application.chats.find_or_initialize_by(number: next_number)
        chat.save if chat.new_record?

        # Store the response for idempotent retries
        Idempotency.store!(header_key: idempotency_key, response_payload: payload)

        render_success(payload, status: :accepted)
      end
      
      # GET /api/v1/applications/:application_id/chats/:id
      def show
        render_success(ChatSerializer.serialize(@chat))
      end
      
      private
      
      def set_application
        @application = Application.find(params[:application_id])
      end
      
      def set_chat
        @chat = @application.chats.find(params[:id])
      end
    end
  end
end
