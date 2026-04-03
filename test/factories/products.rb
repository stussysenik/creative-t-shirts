FactoryBot.define do
  factory :product do
    title { "MyString" }
    slug { "MyString" }
    description { "MyText" }
    tagline { "MyString" }
    base_price_cents { 1 }
    printify_product_id { "MyString" }
    printify_blueprint_id { "MyString" }
    status { 1 }
    featured { false }
  end
end
