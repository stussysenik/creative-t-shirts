FactoryBot.define do
  factory :address do
    user { nil }
    order { nil }
    address_type { 1 }
    first_name { "MyString" }
    last_name { "MyString" }
    line1 { "MyString" }
    line2 { "MyString" }
    city { "MyString" }
    state { "MyString" }
    zip { "MyString" }
    country_code { "MyString" }
    phone { "MyString" }
  end
end
