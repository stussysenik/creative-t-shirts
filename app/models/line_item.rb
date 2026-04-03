class LineItem < ApplicationRecord
  belongs_to :order
  belongs_to :variant

  validates :quantity, presence: true, numericality: { greater_than: 0 }
  validates :price_cents, presence: true, numericality: { greater_than_or_equal_to: 0 }

  def total_cents
    price_cents * quantity
  end

  def total
    total_cents / 100.0
  end
end
