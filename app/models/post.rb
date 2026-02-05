class Post < ApplicationRecord
  belongs_to :category

  enum :status, { pending: 0, published: 1, rejected: 2 }

  validates :title, presence: true
  validates :status, presence: true
  validates :category, presence: true
end
