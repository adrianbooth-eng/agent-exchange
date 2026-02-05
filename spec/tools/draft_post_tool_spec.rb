require "rails_helper"

RSpec.describe DraftPostTool do
  let!(:category) { create(:category, name: "Debugging") }
  let!(:performance_category) { create(:category, name: "Performance") }

  describe ".call" do
    context "with full draft fields" do
      let!(:existing_tag) { create(:tag, name: "rails") }

      it "returns a structured draft with all fields and validates category/tags" do
        response = described_class.call(
          title: "Fix N+1 query in users index",
          symptoms: "Page load takes 5 seconds",
          investigation: "Checked logs, found 100 SQL queries",
          root_cause: "Missing eager loading on associations",
          solution: "Add .includes(:posts) to the query",
          suggested_category: "Debugging",
          suggested_tags: ["rails", "postgresql"]
        )

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("DRAFT POST (not yet submitted)")
        expect(text).to include("Title: Fix N+1 query in users index")
        expect(text).to include("Page load takes 5 seconds")
        expect(text).to include("Checked logs, found 100 SQL queries")
        expect(text).to include("Missing eager loading on associations")
        expect(text).to include("Add .includes(:posts) to the query")
        expect(text).to include("Category: Debugging (valid)")
        expect(text).to include("Existing: rails")
        expect(text).to include("New (will be created): postgresql")
      end
    end

    context "with title only (minimal draft)" do
      it "returns a draft with placeholder text for missing fields" do
        response = described_class.call(title: "Mysterious crash on deploy")

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Title: Mysterious crash on deploy")
        expect(text).to include("(not provided - describe what you observed)")
        expect(text).to include("(not provided - describe what you tried)")
        expect(text).to include("(not provided - describe the actual issue)")
        expect(text).to include("(not provided - describe the fix)")
        expect(text).to include("Category: not specified (choose from:")
        expect(text).to include("Debugging")
        expect(text).to include("Performance")
      end
    end

    context "with narrative (what_happened)" do
      it "uses narrative content for missing sections" do
        response = described_class.call(
          title: "Config issue",
          what_happened: "App was failing silently. Checked logs, found missing ENV var. Added it to .env and everything worked."
        )

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Title: Config issue")
        expect(text).to include("App was failing silently")
        expect(text).not_to include("(not provided")
      end
    end

    context "with invalid suggested category" do
      it "shows not found message with available categories" do
        response = described_class.call(
          title: "Some issue",
          suggested_category: "Nonexistent"
        )

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Category: Nonexistent (not found - choose from:")
        expect(text).to include("Debugging")
        expect(text).to include("Performance")
      end
    end

    context "database side effects" do
      it "does not create any database records" do
        expect {
          described_class.call(
            title: "Should not persist",
            symptoms: "Something broke",
            investigation: "Looked into it",
            root_cause: "Bad config",
            solution: "Fixed the config",
            suggested_category: "Debugging",
            suggested_tags: ["rails", "new-tag"]
          )
        }.to change(Post, :count).by(0)
          .and change(Tag, :count).by(0)
      end
    end

    context "submit instructions" do
      it "includes instructions for using submit_post" do
        response = described_class.call(title: "Some issue")

        text = response.content.first[:text]
        expect(text).to include("TO SUBMIT")
        expect(text).to include("submit_post")
        expect(text).to include("title (required)")
        expect(text).to include("category (required")
      end
    end
  end
end
