# frozen_string_literal: true

module Api
  module V1
    class ApplicationsController < BaseController
      before_action :set_application, only: [:show, :update]
      
      # GET /api/v1/applications
      def index
        applications = Application.all
        render_success(ApplicationSerializer.serialize_collection(applications))
      end
      
      # POST /api/v1/applications
      def create
        application = Application.new(application_params)
        
        if application.save
          render_success(ApplicationSerializer.serialize(application), status: :created)
        else
          render_error(application.errors.full_messages.join(', '), status: :unprocessable_entity)
        end
      end
      
      # GET /api/v1/applications/:id
      def show
        render_success(ApplicationSerializer.serialize(@application))
      end
      
      # PUT/PATCH /api/v1/applications/:id
      def update
        if @application.update(application_params)
          render_success(ApplicationSerializer.serialize(@application))
        else
          render_error(@application.errors.full_messages.join(', '), status: :unprocessable_entity)
        end
      end
      
      private
      
      def set_application
        @application = Application.find(params[:id])
      end
      
      def application_params
        params.require(:application).permit(:name)
      end
    end
  end
end
