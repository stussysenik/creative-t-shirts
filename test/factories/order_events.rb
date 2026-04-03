FactoryBot.define do
  factory :order_event do
    order { nil }
    status { "MyString" }
    metadata { "" }
  end
end
