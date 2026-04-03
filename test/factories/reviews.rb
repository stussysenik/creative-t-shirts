FactoryBot.define do
  factory :review do
    user { nil }
    product { nil }
    rating { 1 }
    body { "MyText" }
  end
end
