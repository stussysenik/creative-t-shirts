FactoryBot.define do
  factory :discount_code do
    code { "MyString" }
    discount_type { 1 }
    discount_value { 1 }
    minimum_order_cents { 1 }
    usage_limit { 1 }
    usage_count { 1 }
    active { false }
    expires_at { "2026-04-03 01:39:37" }
  end
end
