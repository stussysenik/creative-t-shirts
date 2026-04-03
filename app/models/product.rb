class Product < ApplicationRecord
  has_many :variants, dependent: :destroy
  has_many :collection_products, dependent: :destroy
  has_many :collections, through: :collection_products
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy

  include PgSearch::Model
  pg_search_scope :search_by_title, against: [ :title, :tagline, :description ],
    using: { tsearch: { prefix: true } }

  enum :status, { draft: 0, active: 1, archived: 2 }

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true
  validates :base_price_cents, presence: true, numericality: { greater_than: 0 }

  before_validation :generate_slug, on: :create

  scope :featured, -> { where(featured: true) }
  scope :available, -> { active.joins(:variants).where(variants: { in_stock: true }).distinct }

  def price
    base_price_cents / 100.0
  end

  def average_rating
    reviews.average(:rating)&.round(1) || 0
  end

  def in_stock?
    variants.where(in_stock: true).exists?
  end

  private

  def generate_slug
    base = title&.parameterize.presence || SecureRandom.hex(4)
    self.slug ||= base
  end
end
