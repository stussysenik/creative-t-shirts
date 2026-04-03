FactoryBot.define do
  factory :line_item do
    order { nil }
    variant { nil }
    product_title { "MyString" }
    variant_description { "MyString" }
    quantity { 1 }
    price_cents { 1 }
  end
end
