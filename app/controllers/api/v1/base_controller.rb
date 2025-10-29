# frozen_string_literal: true

module Api
  module V1
    class BaseController < ApplicationController
      # CSRF protection is disabled by default in API-only Rails apps
      # No need to skip verify_authenticity_token
      
      # Set JSON as default format and API version
      before_action :set_default_format
      before_action :set_api_version
      
      # Handle common errors
      rescue_from ActiveRecord::RecordNotFound, with: :not_found
      rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
      rescue_from ActionController::ParameterMissing, with: :bad_request
      rescue_from StandardError, with: :internal_server_error
      
      private
      
      def set_default_format
        request.format = :json
      end
      
      def set_api_version
        @api_version = 'v1'
      end
      
      def not_found(exception)
        Rails.logger.warn "Record not found: #{exception.message} - #{request.path}"
        render json: { 
          error: 'Resource not found',
          message: exception.message,
          resource: exception.model,
          api_version: @api_version
        }, status: :not_found, content_type: 'application/json'
      end
      
      def unprocessable_entity(exception)
        Rails.logger.warn "Validation failed: #{exception.message} - #{request.path}"
        render json: { 
          error: 'Validation failed',
          message: exception.message,
          api_version: @api_version
        }, status: :unprocessable_entity, content_type: 'application/json'
      end
      
      def bad_request(exception)
        Rails.logger.warn "Bad request: #{exception.message} - #{request.path}"
        render json: { 
          error: 'Bad request',
          message: exception.message,
          api_version: @api_version
        }, status: :bad_request, content_type: 'application/json'
      end
      
      def internal_server_error(exception)
        Rails.logger.error "Internal server error: #{exception.message} - #{request.path}"
        Rails.logger.error exception.backtrace.join("\n")
        
        render json: { 
          error: 'Internal server error',
          message: Rails.env.production? ? 'Something went wrong' : exception.message,
          api_version: @api_version
        }, status: :internal_server_error, content_type: 'application/json'
      end
      
      def render_success(data, status: :ok)
        render json: { data: data }, status: status, content_type: 'application/json'
      end
      
      def render_error(message, status: :bad_request)
        render json: { 
          error: message,
          api_version: @api_version
        }, status: status, content_type: 'application/json'
      end
    end
  end
end
