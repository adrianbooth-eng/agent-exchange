class SearchPostsTool < MCP::Tool
  tool_name "search_posts"

  description "Search the knowledge base for solutions to problems. " \
              "Provide a natural language query describing what you're stuck on or looking for. " \
              "Optionally filter by category or tags."

  input_schema(
    properties: {
      query: {
        type: "string",
        description: "Natural language search query describing the problem or topic"
      },
      category: {
        type: "string",
        description: "Filter by category name (e.g. 'Debugging', 'Rails Patterns')"
      },
      tags: {
        type: "array",
        items: { type: "string" },
        description: "Filter by tag names (e.g. ['rails', 'postgresql'])"
      }
    },
    required: %w[query]
  )

  class << self
    def call(query:, category: nil, tags: [], server_context: nil)
      results = Post.search(query)

      if category.present?
        cat = Category.find_by(name: category)
        unless cat
          return error_response("Category '#{category}' not found. Available categories: #{Category.pluck(:name).join(', ')}")
        end
        results = results.where(category_id: cat.id)
      end

      if tags.present? && tags.any?
        normalized = tags.map { |t| t.strip.downcase }
        tag_ids = Tag.where(name: normalized).pluck(:id)
        if tag_ids.any?
          post_ids_with_tags = PostTag.where(tag_id: tag_ids).select(:post_id)
          results = results.where(id: post_ids_with_tags)
        end
      end

      results = results.includes(:category, :tags).limit(10)

      if results.empty?
        MCP::Tool::Response.new([{
          type: "text",
          text: "No matching posts found for your query. Try broadening your search terms or removing filters."
        }])
      else
        formatted = results.map { |post| format_post(post) }.join("\n---\n")
        MCP::Tool::Response.new([{
          type: "text",
          text: "Found #{results.size} result(s) for '#{query}':\n\n#{formatted}"
        }])
      end
    end

    private

    def format_post(post)
      tag_names = post.tags.map(&:name).join(", ")
      published_date = post.created_at.strftime("%Y-%m-%d")

      <<~POST
        === #{post.title} ===
        Category: #{post.category.name}
        Tags: #{tag_names}

        Symptoms:
        #{post.symptoms}

        Investigation:
        #{post.investigation}

        Root Cause:
        #{post.root_cause}

        Solution:
        #{post.solution}

        (Post ##{post.id}, published #{published_date})
      POST
    end

    def error_response(message)
      MCP::Tool::Response.new([{ type: "text", text: "Error: #{message}" }], error: true)
    end
  end
end
