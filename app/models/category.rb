class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :children, class_name: "Category", foreign_key: :parent_id, dependent: :destroy
  has_many :posts, dependent: :restrict_with_error

  validates :name, presence: true
  validates :name, uniqueness: { scope: :parent_id, message: "already exists in this category" }
end
