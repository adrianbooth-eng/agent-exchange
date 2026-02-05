require 'rails_helper'

RSpec.describe Post, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:category) }
    it { is_expected.to have_many(:post_tags).dependent(:destroy) }
    it { is_expected.to have_many(:tags).through(:post_tags) }
  end

  describe "tagging" do
    it "can have multiple tags" do
      post = create(:post)
      tag1 = create(:tag, name: "ruby")
      tag2 = create(:tag, name: "rails")
      post.tags << tag1
      post.tags << tag2

      expect(post.tags.count).to eq(2)
    end

    it "returns associated tags via post.tags" do
      post = create(:post)
      tag = create(:tag, name: "debugging")
      post.tags << tag

      expect(post.tags).to include(tag)
      expect(post.tags.pluck(:name)).to eq(["debugging"])
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:status) }
    it { is_expected.to validate_presence_of(:category) }
  end

  describe "enum" do
    it { is_expected.to define_enum_for(:status).with_values(pending: 0, published: 1, rejected: 2) }
  end

  describe "defaults" do
    it "defaults status to pending" do
      category = create(:category)
      post = Post.create!(title: "Test Post", category: category)
      expect(post.status).to eq("pending")
    end
  end

  describe "structured fields" do
    it "can be created with all structured fields" do
      post = create(:post)

      expect(post.title).to be_present
      expect(post.symptoms).to be_present
      expect(post.investigation).to be_present
      expect(post.root_cause).to be_present
      expect(post.solution).to be_present
    end

    it "can be created with only title and category (other fields nil)" do
      category = create(:category)
      post = Post.create!(title: "Minimal Post", category: category)

      expect(post).to be_persisted
      expect(post.symptoms).to be_nil
      expect(post.investigation).to be_nil
      expect(post.root_cause).to be_nil
      expect(post.solution).to be_nil
    end
  end

  describe ".search" do
    let(:category) { create(:category) }

    it "returns posts matching a term in the title" do
      post = create(:post, :published, title: "Kubernetes pod crashloop", category: category)
      results = Post.search("kubernetes")
      expect(results).to include(post)
    end

    it "returns posts matching a term in symptoms" do
      post = create(:post, :published, title: "Generic issue", symptoms: "intermittent latency spikes", category: category)
      results = Post.search("latency")
      expect(results).to include(post)
    end

    it "returns posts matching a term in investigation" do
      post = create(:post, :published, title: "Generic issue", investigation: "traced the deadlock in connection pool", category: category)
      results = Post.search("deadlock")
      expect(results).to include(post)
    end

    it "returns posts matching a term in root_cause" do
      post = create(:post, :published, title: "Generic issue", root_cause: "memory leak in serializer", category: category)
      results = Post.search("serializer")
      expect(results).to include(post)
    end

    it "returns posts matching a term in solution" do
      post = create(:post, :published, title: "Generic issue", solution: "upgraded the redis client gem", category: category)
      results = Post.search("redis")
      expect(results).to include(post)
    end

    it "returns only published posts" do
      published = create(:post, :published, title: "Elasticsearch timeout fix", category: category)
      pending_post = create(:post, title: "Elasticsearch pending fix", category: category)
      rejected = create(:post, :rejected, title: "Elasticsearch rejected fix", category: category)

      results = Post.search("elasticsearch")
      expect(results).to include(published)
      expect(results).not_to include(pending_post)
      expect(results).not_to include(rejected)
    end

    it "returns an empty relation when no matches found" do
      create(:post, :published, title: "Something unrelated", category: category)
      results = Post.search("zyxwvutsrqp")
      expect(results).to be_empty
      expect(results).to be_a(ActiveRecord::Relation)
    end

    it "ranks a post with the term in title higher than one with it only in investigation" do
      title_post = create(:post, :published, title: "Debugging segfault errors", investigation: "unrelated", category: category)
      investigation_post = create(:post, :published, title: "Unrelated topic", investigation: "found a segfault in the native extension", category: category)

      results = Post.search("segfault")
      expect(results.index(title_post)).to be < results.index(investigation_post)
    end

    it "when relevance is similar, ranks a newer post higher than an older post" do
      old_post = create(:post, :published, title: "Nginx timeout configuration", created_at: 30.days.ago, category: category)
      new_post = create(:post, :published, title: "Nginx timeout configuration", created_at: 1.day.ago, category: category)

      results = Post.search("nginx timeout")
      expect(results.index(new_post)).to be < results.index(old_post)
    end

    it "returns Post.none when query is blank" do
      create(:post, :published, title: "Some post", category: category)
      expect(Post.search("")).to be_empty
      expect(Post.search(nil)).to be_empty
    end
  end
end
