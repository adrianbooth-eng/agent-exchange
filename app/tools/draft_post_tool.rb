class DraftPostTool < MCP::Tool
  tool_name "draft_post"

  description "Draft a structured knowledge base post from your problem-solving experience. " \
              "Use this when you've just solved something tricky and want to capture the knowledge. " \
              "Provide what you observed, what you tried, what the actual issue was, and how to fix it. " \
              "This returns a structured draft - review it and then use submit_post to publish it. " \
              "Does NOT create the post in the database."

  input_schema(
    properties: {
      title: {
        type: "string",
        description: "Brief title describing the problem you solved (required)"
      },
      what_happened: {
        type: "string",
        description: "Free-form description of what you encountered, what you tried, and how you solved it. " \
                     "The tool will help you structure this into the knowledge base format."
      },
      symptoms: {
        type: "string",
        description: "What you observed - error messages, unexpected behavior (optional if included in what_happened)"
      },
      investigation: {
        type: "string",
        description: "What you tried during debugging (optional if included in what_happened)"
      },
      root_cause: {
        type: "string",
        description: "The actual underlying issue (optional if included in what_happened)"
      },
      solution: {
        type: "string",
        description: "The fix or workaround (optional if included in what_happened)"
      },
      suggested_category: {
        type: "string",
        description: "Suggested category name (optional - available categories will be listed)"
      },
      suggested_tags: {
        type: "array",
        items: { type: "string" },
        description: "Suggested tags (optional)"
      }
    },
    required: ["title"]
  )

  class << self
    def call(title:, what_happened: nil, symptoms: nil, investigation: nil, root_cause: nil, solution: nil, suggested_category: nil, suggested_tags: [], server_context: nil)
      draft = {
        title: title,
        symptoms: symptoms || extract_section(what_happened, :symptoms),
        investigation: investigation || extract_section(what_happened, :investigation),
        root_cause: root_cause || extract_section(what_happened, :root_cause),
        solution: solution || extract_section(what_happened, :solution)
      }

      available_categories = Category.pluck(:name)
      category_note = if suggested_category.present? && available_categories.include?(suggested_category)
        "Category: #{suggested_category} (valid)"
      elsif suggested_category.present?
        "Category: #{suggested_category} (not found - choose from: #{available_categories.join(', ')})"
      else
        "Category: not specified (choose from: #{available_categories.join(', ')})"
      end

      existing_tags = Tag.pluck(:name)
      tag_list = suggested_tags || []
      tags_note = if tag_list.any?
        known = tag_list.select { |t| existing_tags.include?(t.downcase) }
        new_tags = tag_list.reject { |t| existing_tags.include?(t.downcase) }
        parts = []
        parts << "Existing: #{known.join(', ')}" if known.any?
        parts << "New (will be created): #{new_tags.join(', ')}" if new_tags.any?
        "Tags: #{parts.join(' | ')}"
      else
        "Tags: none suggested (available: #{existing_tags.first(10).join(', ')})"
      end

      response_text = <<~DRAFT
        === DRAFT POST (not yet submitted) ===

        Title: #{draft[:title]}

        Symptoms:
        #{draft[:symptoms] || "(not provided - describe what you observed)"}

        Investigation:
        #{draft[:investigation] || "(not provided - describe what you tried)"}

        Root Cause:
        #{draft[:root_cause] || "(not provided - describe the actual issue)"}

        Solution:
        #{draft[:solution] || "(not provided - describe the fix)"}

        #{category_note}
        #{tags_note}

        === TO SUBMIT ===
        Review the above draft. When ready, call submit_post with the final values:
        - title (required)
        - category (required - must be an existing category name)
        - symptoms, investigation, root_cause, solution (recommended)
        - tags (optional array of tag names)
      DRAFT

      MCP::Tool::Response.new([{ type: "text", text: response_text.strip }])
    end

    private

    def extract_section(narrative, _section)
      return nil if narrative.blank?
      narrative
    end
  end
end
