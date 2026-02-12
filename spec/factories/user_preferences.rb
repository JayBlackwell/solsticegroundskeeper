FactoryBot.define do
  factory :user_preference do
    user { nil }
    preference_key { "MyString" }
    preference_value { "MyText" }
  end
end
