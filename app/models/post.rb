class Post < ApplicationRecord
  belongs_to :category
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags

  enum :status, { pending: 0, published: 1, rejected: 2 }

  validates :title, presence: true
  validates :status, presence: true
  validates :category, presence: true

  scope :search, ->(query) {
    return none if query.blank?

    sanitized_query = connection.quote(query)
    tsquery_sql = "plainto_tsquery('english', #{sanitized_query})"

    published
      .where("search_vector @@ #{tsquery_sql}")
      .includes(:category, :tags)
      .order(
        Arel.sql(
          "ts_rank(search_vector, #{tsquery_sql}) + " \
          "(1.0 / (1.0 + EXTRACT(EPOCH FROM (NOW() - posts.created_at)) / 86400.0)) DESC"
        )
      )
  }
end
