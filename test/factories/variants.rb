FactoryBot.define do
  factory :variant do
    product { nil }
    printify_variant_id { "MyString" }
    size { 1 }
    color { "MyString" }
    color_hex { "MyString" }
    price_cents { 1 }
    sku { "MyString" }
    in_stock { false }
  end
end
