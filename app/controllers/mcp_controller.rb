class McpController < ActionController::API
  def handle
    server = Rails.application.config.mcp_server
    response_body = server.handle_json(request.body.read)
    render json: response_body
  end
end
