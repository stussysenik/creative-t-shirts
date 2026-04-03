class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorited_products, through: :favorites, source: :product
  has_many :addresses, dependent: :destroy
  belongs_to :referred_by, class_name: "User", optional: true
  has_many :referrals, class_name: "User", foreign_key: :referred_by_id

  enum :role, { customer: 0, admin: 1 }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  before_create :generate_referral_code

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, length: { maximum: 100 }

  def admin?
    role == "admin"
  end

  private

  def generate_referral_code
    self.referral_code ||= SecureRandom.hex(6)
  end
end
