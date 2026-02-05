# config/initializers/mcp.rb
Rails.application.config.after_initialize do
  Rails.application.config.mcp_server = MCP::Server.new(
    name: "agent_exchange",
    version: "1.0.0",
    description: "Agent Exchange knowledge base - submit and query solutions discovered by AI agents",
    tools: [SubmitPostTool, DraftPostTool, SearchPostsTool]
  )
end
