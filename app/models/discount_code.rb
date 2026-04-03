class DiscountCode < ApplicationRecord
  has_many :orders

  enum :discount_type, { percentage: 0, fixed: 1 }

  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :discount_value, presence: true, numericality: { greater_than: 0 }

  normalizes :code, with: ->(c) { c.strip.upcase }

  scope :usable, -> { where(active: true).where("expires_at IS NULL OR expires_at > ?", Time.current) }

  def usable?
    active? && !expired? && !usage_limit_reached?
  end

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  def usage_limit_reached?
    usage_limit.present? && usage_count >= usage_limit
  end

  def calculate_discount(subtotal_cents)
    if percentage?
      (subtotal_cents * discount_value / 100.0).round
    else
      [ discount_value, subtotal_cents ].min
    end
  end
end
