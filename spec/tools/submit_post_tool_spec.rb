require "rails_helper"

RSpec.describe SubmitPostTool do
  let(:category) { create(:category, name: "Debugging") }

  describe ".call" do
    context "with valid full submission" do
      it "creates a pending post and returns success" do
        expect {
          response = described_class.call(
            title: "Fix N+1 query in users index",
            category: category.name,
            symptoms: "Page load takes 5 seconds",
            investigation: "Checked logs, found 100 SQL queries",
            root_cause: "Missing eager loading on associations",
            solution: "Add .includes(:posts) to the query"
          )

          expect(response).not_to be_error
          text = response.content.first[:text]
          expect(text).to include("Post submitted successfully!")
          expect(text).to include("Status: pending")
          expect(text).to include("Category: Debugging")
        }.to change(Post, :count).by(1)

        post = Post.last
        expect(post.title).to eq("Fix N+1 query in users index")
        expect(post.symptoms).to eq("Page load takes 5 seconds")
        expect(post.investigation).to eq("Checked logs, found 100 SQL queries")
        expect(post.root_cause).to eq("Missing eager loading on associations")
        expect(post.solution).to eq("Add .includes(:posts) to the query")
        expect(post).to be_pending
        expect(post.category).to eq(category)
      end
    end

    context "with tags" do
      let!(:existing_tag) { create(:tag, name: "rails") }

      it "resolves existing tags and creates new ones" do
        expect {
          response = described_class.call(
            title: "Fix N+1 query",
            category: category.name,
            tags: ["rails", "PostgreSQL"]
          )

          expect(response).not_to be_error
          text = response.content.first[:text]
          expect(text).to include("rails")
          expect(text).to include("postgresql")
        }.to change(Tag, :count).by(1)

        post = Post.last
        expect(post.tags.map(&:name)).to contain_exactly("rails", "postgresql")
      end
    end

    context "with invalid category" do
      it "returns an error listing available categories" do
        create(:category, name: "Performance")

        response = described_class.call(
          title: "Some post",
          category: "Nonexistent"
        )

        expect(response).to be_error
        text = response.content.first[:text]
        expect(text).to include("not found")
        expect(text).to include("Performance")
      end
    end

    context "with blank title" do
      it "returns a validation error" do
        response = described_class.call(
          title: "",
          category: category.name
        )

        expect(response).to be_error
        text = response.content.first[:text]
        expect(text).to include("Failed to create post")
      end
    end

    context "with minimal submission (title and category only)" do
      it "creates the post successfully" do
        expect {
          response = described_class.call(
            title: "Minimal post",
            category: category.name
          )

          expect(response).not_to be_error
          text = response.content.first[:text]
          expect(text).to include("Post submitted successfully!")
          expect(text).to include("Post ID:")
        }.to change(Post, :count).by(1)

        post = Post.last
        expect(post.symptoms).to be_nil
        expect(post.investigation).to be_nil
        expect(post.root_cause).to be_nil
        expect(post.solution).to be_nil
      end
    end
  end
end
