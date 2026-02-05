class Post < ApplicationRecord
  belongs_to :category
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags

  enum :status, { pending: 0, published: 1, rejected: 2 }

  validates :title, presence: true
  validates :status, presence: true
  validates :category, presence: true
end
