module Api
  module V1
    class BaseController < ActionController::API
      private

      def render_errors(model)
        render json: { errors: model.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end
end
