class OrderEvent < ApplicationRecord
  belongs_to :order

  validates :status, presence: true

  scope :chronological, -> { order(created_at: :asc) }
end
