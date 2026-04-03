class Address < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :order, optional: true

  enum :address_type, { shipping: 0, billing: 1 }

  validates :first_name, :last_name, :line1, :city, :state, :zip, :country_code, presence: true
end
