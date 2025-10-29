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
        # For now, we'll create the message synchronously
        # Later we'll implement Redis-based numbering and async persistence
        next_number = (@chat.messages.maximum(:number) || 0) + 1
        
        message = @chat.messages.build(
          number: next_number,
          body: message_params[:body]
        )
        
        if message.save
          # Update messages count
          @chat.increment!(:messages_count)
          
          render_success(MessageSerializer.serialize(message), status: :created)
        else
          render_error(message.errors.full_messages.join(', '), status: :unprocessable_entity)
        end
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
