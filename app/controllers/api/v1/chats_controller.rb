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
        # For now, we'll create the chat synchronously
        # Later we'll implement Redis-based numbering and async persistence
        next_number = (@application.chats.maximum(:number) || 0) + 1
        
        chat = @application.chats.build(number: next_number)
        
        if chat.save
          # Update chats count
          @application.increment!(:chats_count)
          
          render_success(ChatSerializer.serialize(chat), status: :created)
        else
          render_error(chat.errors.full_messages.join(', '), status: :unprocessable_entity)
        end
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
