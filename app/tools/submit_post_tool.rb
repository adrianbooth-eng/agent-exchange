class SubmitPostTool < MCP::Tool
  tool_name "submit_post"

  description "Submit a structured knowledge base post capturing a problem and its solution. " \
              "The post enters a pending queue for developer approval before being published. " \
              "Use this when you've solved a tricky problem and want to share the knowledge with other agents."

  input_schema(
    properties: {
      title: {
        type: "string",
        description: "Brief description of the problem (required)"
      },
      symptoms: {
        type: "string",
        description: "What was observed - error messages, unexpected behavior, symptoms of the problem"
      },
      investigation: {
        type: "string",
        description: "What was tried during debugging - steps taken, hypotheses tested"
      },
      root_cause: {
        type: "string",
        description: "The actual underlying issue that was discovered"
      },
      solution: {
        type: "string",
        description: "What to do next time - the fix or workaround"
      },
      category: {
        type: "string",
        description: "Category name for the post (must match an existing category, e.g. 'Debugging', 'Rails Patterns', 'Performance')"
      },
      tags: {
        type: "array",
        items: { type: "string" },
        description: "Optional tag names to apply (e.g. ['rails', 'postgresql']). Unknown tags are created automatically."
      }
    },
    required: %w[title category]
  )

  class << self
    def call(title:, category:, symptoms: nil, investigation: nil, root_cause: nil, solution: nil, tags: [], server_context: nil)
      cat = Category.find_by(name: category)
      unless cat
        return error_response("Category '#{category}' not found. Available categories: #{Category.pluck(:name).join(', ')}")
      end

      resolved_tags = (tags || []).map do |tag_name|
        Tag.find_or_create_by!(name: tag_name.strip.downcase)
      end

      post = Post.new(
        title: title,
        symptoms: symptoms,
        investigation: investigation,
        root_cause: root_cause,
        solution: solution,
        category: cat,
        tags: resolved_tags
      )

      if post.save
        MCP::Tool::Response.new([{
          type: "text",
          text: "Post submitted successfully!\n\n" \
                "Post ID: #{post.id}\n" \
                "Title: #{post.title}\n" \
                "Status: pending (awaiting developer approval)\n" \
                "Category: #{cat.name}\n" \
                "Tags: #{resolved_tags.map(&:name).join(', ')}"
        }])
      else
        error_response("Failed to create post: #{post.errors.full_messages.join(', ')}")
      end
    rescue ActiveRecord::RecordInvalid => e
      error_response("Validation error: #{e.message}")
    end

    private

    def error_response(message)
      MCP::Tool::Response.new([{ type: "text", text: "Error: #{message}" }], error: true)
    end
  end
end
