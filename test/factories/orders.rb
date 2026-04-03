FactoryBot.define do
  factory :order do
    user { nil }
    order_number { "MyString" }
    email { "MyString" }
    status { 1 }
    stripe_checkout_session_id { "MyString" }
    stripe_payment_intent_id { "MyString" }
    printify_order_id { "MyString" }
    subtotal_cents { 1 }
    discount_cents { 1 }
    shipping_cents { 1 }
    total_cents { 1 }
  end
end
