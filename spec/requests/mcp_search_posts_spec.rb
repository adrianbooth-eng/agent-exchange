require "rails_helper"

RSpec.describe "MCP search_posts tool", type: :request do
  let(:json_headers) { { "CONTENT_TYPE" => "application/json" } }
  let!(:category) { create(:category, name: "Debugging") }

  # Helper to create published posts with search_vector populated
  def create_searchable_post(**attrs)
    create(:post, :published, **attrs)
  end

  describe "tools/list" do
    let(:payload) do
      {
        jsonrpc: "2.0",
        id: 1,
        method: "tools/list",
        params: {}
      }
    end

    it "includes search_posts tool" do
      post "/mcp", params: payload.to_json, headers: json_headers

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      tools = body.dig("result", "tools")
      tool_names = tools.map { |t| t["name"] }
      expect(tool_names).to include("search_posts")
    end
  end

  describe "POST /mcp with tools/call search_posts" do
    context "with a matching query" do
      it "returns results via MCP JSON-RPC" do
        searchable = create_searchable_post(
          title: "Webpack bundle analyzer setup",
          symptoms: "Bundle size keeps growing uncontrolled",
          investigation: "Ran webpack stats and found duplicate lodash",
          root_cause: "Multiple versions of lodash bundled",
          solution: "Use webpack-bundle-analyzer and deduplicate",
          category: category
        )

        payload = {
          jsonrpc: "2.0",
          id: 2,
          method: "tools/call",
          params: {
            name: "search_posts",
            arguments: { query: "webpack bundle" }
          }
        }

        post "/mcp", params: payload.to_json, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        expect(body["jsonrpc"]).to eq("2.0")
        expect(body["id"]).to eq(2)

        content = body.dig("result", "content")
        expect(content).to be_an(Array)
        text = content.first["text"]
        expect(text).to include("Found 1 result(s)")
        expect(text).to include("Webpack bundle analyzer setup")
        expect(text).to include("Bundle size keeps growing uncontrolled")
        expect(text).to include("Use webpack-bundle-analyzer and deduplicate")
        expect(text).to include("Category: Debugging")
      end
    end

    context "with no matching query" do
      it "returns a no-results message" do
        create_searchable_post(title: "Something else entirely", category: category)

        payload = {
          jsonrpc: "2.0",
          id: 3,
          method: "tools/call",
          params: {
            name: "search_posts",
            arguments: { query: "zyxwvutsrqpnonexistent" }
          }
        }

        post "/mcp", params: payload.to_json, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        content = body.dig("result", "content")
        text = content.first["text"]
        expect(text).to include("No matching posts found")
      end
    end

    context "with category filter" do
      let!(:performance_category) { create(:category, name: "Performance") }

      it "narrows results by category" do
        matching = create_searchable_post(title: "Nginx proxy timeout configuration", category: category)
        other = create_searchable_post(title: "Nginx proxy timeout benchmarks", category: performance_category)

        payload = {
          jsonrpc: "2.0",
          id: 4,
          method: "tools/call",
          params: {
            name: "search_posts",
            arguments: { query: "nginx proxy timeout", category: "Debugging" }
          }
        }

        post "/mcp", params: payload.to_json, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        content = body.dig("result", "content")
        text = content.first["text"]
        expect(text).to include("Nginx proxy timeout configuration")
        expect(text).not_to include("Nginx proxy timeout benchmarks")
      end
    end

    context "with tags filter" do
      it "narrows results by tags" do
        tag_ruby = create(:tag, name: "ruby")
        tag_python = create(:tag, name: "python")

        ruby_post = create_searchable_post(title: "Memory leak profiling technique", category: category)
        ruby_post.tags << tag_ruby

        python_post = create_searchable_post(title: "Memory leak detection method", category: category)
        python_post.tags << tag_python

        payload = {
          jsonrpc: "2.0",
          id: 5,
          method: "tools/call",
          params: {
            name: "search_posts",
            arguments: { query: "memory leak", tags: ["ruby"] }
          }
        }

        post "/mcp", params: payload.to_json, headers: json_headers

        expect(response).to have_http_status(:ok)

        body = JSON.parse(response.body)
        content = body.dig("result", "content")
        text = content.first["text"]
        expect(text).to include("Memory leak profiling technique")
        expect(text).not_to include("Memory leak detection method")
      end
    end

    context "with invalid category" do
      it "returns an error response with isError true" do
        payload = {
          jsonrpc: "2.0",
          id: 6,
          method: "tools/call",
          params: {
            name: "search_posts",
            arguments: { query: "anything", category: "Nonexistent" }
          }
        }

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
