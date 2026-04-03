class Collection < ApplicationRecord
  has_many :collection_products, -> { order(position: :asc) }, dependent: :destroy
  has_many :products, through: :collection_products

  validates :title, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :generate_slug, on: :create

  scope :ordered, -> { order(position: :asc) }

  private

  def generate_slug
    self.slug ||= title&.parameterize
  end
end
