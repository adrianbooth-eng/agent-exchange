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
end
