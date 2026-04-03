class Review < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :user_id, uniqueness: { scope: :product_id, message: "has already reviewed this product" }
  validates :body, length: { maximum: 2000 }

  scope :recent, -> { order(created_at: :desc) }
end
