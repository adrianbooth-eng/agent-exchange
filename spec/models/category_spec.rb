require 'rails_helper'

RSpec.describe Category, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:parent).class_name("Category").optional }
    it { is_expected.to have_many(:children).class_name("Category").with_foreign_key(:parent_id).dependent(:destroy) }
    it { is_expected.to have_many(:posts).dependent(:restrict_with_error) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }

    describe "name uniqueness scoped to parent_id" do
      subject { create(:category) }

      it { is_expected.to validate_uniqueness_of(:name).scoped_to(:parent_id).with_message("already exists in this category") }
    end
  end

  describe "hierarchy" do
    it "allows creating a child category under a parent" do
      parent = create(:category, name: "Parent")
      child = create(:category, name: "Child", parent: parent)

      expect(child.parent).to eq(parent)
      expect(parent.children).to include(child)
    end

    it "allows two categories with the same name under different parents" do
      parent_a = create(:category, name: "Parent A")
      parent_b = create(:category, name: "Parent B")

      child_a = create(:category, name: "Shared Name", parent: parent_a)
      child_b = build(:category, name: "Shared Name", parent: parent_b)

      expect(child_b).to be_valid
    end

    it "does not allow two categories with the same name under the same parent" do
      parent = create(:category, name: "Parent")
      create(:category, name: "Duplicate", parent: parent)
      duplicate = build(:category, name: "Duplicate", parent: parent)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to include("already exists in this category")
    end

    it "allows top-level categories without a parent" do
      category = build(:category, parent: nil)
      expect(category).to be_valid
    end
  end
end
