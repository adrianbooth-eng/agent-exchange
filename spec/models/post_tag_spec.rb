require 'rails_helper'

RSpec.describe PostTag, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:post) }
    it { is_expected.to belong_to(:tag) }
  end

  describe "validations" do
    subject { create(:post_tag) }

    it { is_expected.to validate_uniqueness_of(:tag_id).scoped_to(:post_id).with_message("has already been applied to this post") }
  end

  describe "duplicate tagging prevention" do
    it "prevents the same tag from being applied to a post twice" do
      post = create(:post)
      tag = create(:tag)
      create(:post_tag, post: post, tag: tag)

      duplicate = build(:post_tag, post: post, tag: tag)
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:tag_id]).to include("has already been applied to this post")
    end
  end
end
