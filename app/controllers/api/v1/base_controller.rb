module Api
  module V1
    class BaseController < ActionController::API
      rescue_from ActiveRecord::RecordNotFound do |_exception|
        render json: { error: "Record not found" }, status: :not_found
      end

      private

      def render_errors(model)
        render json: { errors: model.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end
end
