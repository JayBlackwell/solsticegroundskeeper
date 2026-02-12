FactoryBot.define do
  factory :pin_placement do
    pin_location { nil }
    placement_date { "2026-02-10" }
    hole_number { 1 }
    notes { "MyText" }
    deleted_at { "2026-02-10 07:54:08" }
  end
end
