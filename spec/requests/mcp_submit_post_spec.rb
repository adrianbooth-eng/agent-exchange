require "rails_helper"

RSpec.describe "MCP submit_post tool", type: :request do
  let(:json_headers) { { "CONTENT_TYPE" => "application/json" } }
  let!(:category) { create(:category, name: "Debugging") }

  describe "POST /mcp with tools/call submit_post" do
    context "with full arguments" do
      let(:payload) do
        {
          jsonrpc: "2.0",
          id: 1,
          method: "tools/call",
          params: {
            name: "submit_post",
            arguments: {
              title: "Fix N+1 query in users index",
              category: "Debugging",
              symptoms: "Page load takes 5 seconds",
              investigation: "Checked logs, found 100 SQL queries",
              root_cause: "Missing eager loading on associations",
              solution: "Add .includes(:posts) to the query"
            }
          }
        }
      end

      it "creates a post and returns success via MCP" do
        expect {
          post "/mcp", params: payload.to_json, headers: json_headers
        }.to change(Post, :count).by(1)

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body["jsonrpc"]).to eq("2.0")
        expect(body["id"]).to eq(1)

        content = body.dig("result", "content")
        expect(content).to be_an(Array)
        text = content.first["text"]
        expect(text).to include("Post submitted successfully!")
        expect(text).to include("Post ID:")
        expect(text).to include("Category: Debugging")
        expect(text).to include("pending")

        created_post = Post.last
        expect(created_post.title).to eq("Fix N+1 query in users index")
        expect(created_post).to be_pending
      end
    end

    context "with tags" do
      let!(:existing_tag) { create(:tag, name: "rails") }

      let(:payload) do
        {
          jsonrpc: "2.0",
          id: 2,
          method: "tools/call",
          params: {
            name: "submit_post",
            arguments: {
              title: "Database timeout fix",
              category: "Debugging",
              symptoms: "Queries timing out",
              tags: ["rails", "postgresql"]
            }
          }
        }
      end

      it "creates a post with resolved tags" do
        expect {
          post "/mcp", params: payload.to_json, headers: json_headers
        }.to change(Post, :count).by(1)

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        content = body.dig("result", "content")
        text = content.first["text"]
        expect(text).to include("Post submitted successfully!")
        expect(text).to include("rails")
        expect(text).to include("postgresql")

        created_post = Post.last
        expect(created_post.tags.map(&:name)).to contain_exactly("rails", "postgresql")
      end
    end

    context "with invalid category" do
      let(:payload) do
        {
          jsonrpc: "2.0",
          id: 3,
          method: "tools/call",
          params: {
            name: "submit_post",
            arguments: {
              title: "Some post",
              category: "Nonexistent"
            }
          }
        }
      end

      it "returns an error response with available categories" do
        post "/mcp", params: payload.to_json, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        content = body.dig("result", "content")
        text = content.first["text"]
        expect(text).to include("not found")
        expect(body.dig("result", "isError")).to be true
      end
    end
  end
end
