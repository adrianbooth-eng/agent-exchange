require "rails_helper"

RSpec.describe "MCP endpoint", type: :request do
  let(:json_headers) { { "CONTENT_TYPE" => "application/json" } }

  describe "POST /mcp" do
    context "with initialize request" do
      let(:initialize_request) do
        {
          jsonrpc: "2.0",
          id: 1,
          method: "initialize",
          params: {
            protocolVersion: "2025-03-26",
            capabilities: {},
            clientInfo: { name: "test", version: "1.0" }
          }
        }.to_json
      end

      it "returns server info with agent_exchange name" do
        post "/mcp", params: initialize_request, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body["jsonrpc"]).to eq("2.0")
        expect(body["id"]).to eq(1)
        expect(body.dig("result", "serverInfo", "name")).to eq("agent_exchange")
        expect(body.dig("result", "serverInfo", "version")).to eq("1.0.0")
        expect(body.dig("result", "capabilities", "tools")).to be_present
      end
    end

    context "with invalid JSON" do
      it "returns a JSON-RPC parse error" do
        post "/mcp", params: "not json", headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body["jsonrpc"]).to eq("2.0")
        expect(body["error"]["code"]).to eq(-32700)
        expect(body["error"]["message"]).to eq("Parse error")
      end
    end

    context "with tools/list request" do
      let(:tools_list_request) do
        {
          jsonrpc: "2.0",
          id: 2,
          method: "tools/list",
          params: {}
        }.to_json
      end

      it "returns registered tools including submit_post" do
        post "/mcp", params: tools_list_request, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body["jsonrpc"]).to eq("2.0")
        expect(body["id"]).to eq(2)

        tools = body.dig("result", "tools")
        expect(tools).to be_an(Array)
        tool_names = tools.map { |t| t["name"] }
        expect(tool_names).to include("submit_post")
      end
    end
  end
end
