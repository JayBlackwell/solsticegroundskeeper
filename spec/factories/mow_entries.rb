FactoryBot.define do
  factory :mow_entry do
    mow_pattern { nil }
    mow_date { "2026-02-11" }
    direction { "MyString" }
    notes { "MyText" }
    deleted_at { "2026-02-11 10:45:17" }
  end
end
