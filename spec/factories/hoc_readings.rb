FactoryBot.define do
  factory :hoc_reading do
    hoc_area { nil }
    reading_date { "2026-02-10" }
    measurement { "9.99" }
    notes { "MyText" }
    deleted_at { "2026-02-10 07:17:57" }
  end
end
