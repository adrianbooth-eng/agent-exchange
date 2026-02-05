require "rails_helper"

RSpec.describe SearchPostsTool do
  let(:category) { create(:category, name: "Debugging") }

  # Helper to create published posts with search_vector populated
  # The PostgreSQL trigger populates search_vector on INSERT, so
  # factory-created posts with :published trait already have it.
  def create_searchable_post(**attrs)
    create(:post, :published, **attrs)
  end

  describe ".call" do
    context "with a matching query" do
      it "returns matching posts with all fields" do
        post = create_searchable_post(
          title: "Kubernetes pod crashloop fix",
          symptoms: "Pod keeps restarting every 30 seconds",
          investigation: "Checked logs and found OOMKilled events",
          root_cause: "Memory limit set too low for the Java process",
          solution: "Increased memory limit to 512Mi in deployment spec",
          category: category
        )

        response = described_class.call(query: "kubernetes crashloop")

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Found 1 result(s)")
        expect(text).to include("Kubernetes pod crashloop fix")
        expect(text).to include("Category: Debugging")
        expect(text).to include("Pod keeps restarting every 30 seconds")
        expect(text).to include("Checked logs and found OOMKilled events")
        expect(text).to include("Memory limit set too low for the Java process")
        expect(text).to include("Increased memory limit to 512Mi in deployment spec")
        expect(text).to include("Post ##{post.id}")
      end
    end

    context "with no matching results" do
      it "returns a helpful message, not an error" do
        create_searchable_post(title: "Unrelated post", category: category)

        response = described_class.call(query: "zyxwvutsrqpnonexistent")

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("No matching posts found")
        expect(text).to include("Try broadening your search")
      end
    end

    context "with category filter" do
      let(:performance_category) { create(:category, name: "Performance") }

      it "filters results by category name" do
        matching = create_searchable_post(title: "Redis timeout fix", category: category)
        other = create_searchable_post(title: "Redis timeout tuning", category: performance_category)

        response = described_class.call(query: "redis timeout", category: "Debugging")

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Redis timeout fix")
        expect(text).not_to include("Redis timeout tuning")
      end
    end

    context "with invalid category" do
      it "returns an error listing available categories" do
        category # ensure Debugging exists
        create(:category, name: "Performance")

        response = described_class.call(query: "something", category: "Nonexistent")

        expect(response).to be_error
        text = response.content.first[:text]
        expect(text).to include("not found")
        expect(text).to include("Debugging")
        expect(text).to include("Performance")
      end
    end

    context "with tag filter" do
      it "filters results by tag names" do
        tag_rails = create(:tag, name: "rails")
        tag_go = create(:tag, name: "go")

        rails_post = create_searchable_post(title: "Database timeout fix", category: category)
        rails_post.tags << tag_rails

        go_post = create_searchable_post(title: "Database timeout handling", category: category)
        go_post.tags << tag_go

        response = described_class.call(query: "database timeout", tags: ["rails"])

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Database timeout fix")
        expect(text).not_to include("Database timeout handling")
      end
    end

    context "with combined query + category + tags" do
      let(:performance_category) { create(:category, name: "Performance") }

      it "applies all filters together" do
        tag_pg = create(:tag, name: "postgresql")

        # Matches all filters
        target = create_searchable_post(
          title: "Slow query optimization guide",
          category: category
        )
        target.tags << tag_pg

        # Matches query + category but not tag
        no_tag = create_searchable_post(
          title: "Slow query debugging tips",
          category: category
        )

        # Matches query + tag but not category
        wrong_cat = create_searchable_post(
          title: "Slow query performance tuning",
          category: performance_category
        )
        wrong_cat.tags << tag_pg

        response = described_class.call(query: "slow query", category: "Debugging", tags: ["postgresql"])

        expect(response).not_to be_error
        text = response.content.first[:text]
        expect(text).to include("Slow query optimization guide")
        expect(text).not_to include("Slow query debugging tips")
        expect(text).not_to include("Slow query performance tuning")
      end
    end

    context "result formatting" do
      it "includes all post fields in structured format" do
        tag = create(:tag, name: "docker")
        post = create_searchable_post(
          title: "Container networking issue",
          symptoms: "Containers cannot reach each other",
          investigation: "Checked bridge network configuration",
          root_cause: "Docker network was using wrong subnet",
          solution: "Recreated the Docker network with correct CIDR",
          category: category
        )
        post.tags << tag

        response = described_class.call(query: "container networking")

        text = response.content.first[:text]
        expect(text).to include("=== Container networking issue ===")
        expect(text).to include("Category: Debugging")
        expect(text).to include("Tags: docker")
        expect(text).to include("Symptoms:")
        expect(text).to include("Containers cannot reach each other")
        expect(text).to include("Investigation:")
        expect(text).to include("Checked bridge network configuration")
        expect(text).to include("Root Cause:")
        expect(text).to include("Docker network was using wrong subnet")
        expect(text).to include("Solution:")
        expect(text).to include("Recreated the Docker network with correct CIDR")
        expect(text).to include("Post ##{post.id}")
      end
    end
  end
end
