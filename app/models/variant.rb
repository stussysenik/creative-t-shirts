class Variant < ApplicationRecord
  belongs_to :product
  has_many :line_items, dependent: :restrict_with_error

  enum :size, { xs: 0, s: 1, m: 2, l: 3, xl: 4, xxl: 5, xxxl: 6 }

  validates :size, presence: true
  validates :color, presence: true
  validates :price_cents, presence: true, numericality: { greater_than: 0 }

  scope :in_stock, -> { where(in_stock: true) }

  def price
    price_cents / 100.0
  end

  def display_name
    "#{color} / #{size.upcase}"
  end
end
