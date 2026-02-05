require "rails_helper"

RSpec.describe "MCP draft_post tool", type: :request do
  let(:json_headers) { { "CONTENT_TYPE" => "application/json" } }
  let!(:category) { create(:category, name: "Debugging") }

  describe "POST /mcp with tools/call draft_post" do
    context "with title and narrative" do
      let(:payload) do
        {
          jsonrpc: "2.0",
          id: 1,
          method: "tools/call",
          params: {
            name: "draft_post",
            arguments: {
              title: "Missing config causes silent failure",
              what_happened: "App was failing silently. Checked logs, found missing ENV var."
            }
          }
        }
      end

      it "returns a structured draft without creating a post" do
        expect {
          post "/mcp", params: payload.to_json, headers: json_headers
        }.not_to change(Post, :count)

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body["jsonrpc"]).to eq("2.0")
        expect(body["id"]).to eq(1)

        content = body.dig("result", "content")
        expect(content).to be_an(Array)
        text = content.first["text"]
        expect(text).to include("DRAFT POST (not yet submitted)")
        expect(text).to include("Title: Missing config causes silent failure")
        expect(text).to include("App was failing silently")
        expect(text).to include("TO SUBMIT")
      end
    end

    context "with category and tags" do
      let!(:existing_tag) { create(:tag, name: "rails") }

      let(:payload) do
        {
          jsonrpc: "2.0",
          id: 2,
          method: "tools/call",
          params: {
            name: "draft_post",
            arguments: {
              title: "Database timeout fix",
              symptoms: "Queries timing out after 30s",
              root_cause: "Missing index on users.email",
              solution: "Added index to users.email column",
              suggested_category: "Debugging",
              suggested_tags: ["rails", "postgresql"]
            }
          }
        }
      end

      it "returns draft with category validation and tag status" do
        post "/mcp", params: payload.to_json, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        content = body.dig("result", "content")
        text = content.first["text"]
        expect(text).to include("Category: Debugging (valid)")
        expect(text).to include("Existing: rails")
        expect(text).to include("New (will be created): postgresql")
        expect(text).to include("Queries timing out after 30s")
        expect(text).to include("Missing index on users.email")
        expect(text).to include("Added index to users.email column")
      end
    end
  end
end
