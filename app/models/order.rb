class Order < ApplicationRecord
  belongs_to :user, optional: true
  has_many :line_items, dependent: :destroy
  has_many :order_events, dependent: :destroy
  has_one :shipping_address, -> { where(address_type: :shipping) }, class_name: "Address"
  belongs_to :discount_code, optional: true

  enum :status, {
    pending: 0,
    paid: 1,
    submitted: 2,
    in_production: 3,
    shipped: 4,
    delivered: 5,
    cancelled: 6
  }

  validates :order_number, presence: true, uniqueness: true
  validates :email, presence: true

  before_validation :generate_order_number, on: :create

  scope :recent, -> { order(created_at: :desc) }

  def total
    total_cents.to_i / 100.0
  end

  def record_event!(new_status, metadata = {})
    update!(status: new_status)
    order_events.create!(status: new_status, metadata: metadata)
  end

  private

  def generate_order_number
    self.order_number ||= "CT-#{Time.current.strftime('%Y%m%d')}-#{SecureRandom.hex(4).upcase}"
  end
end
