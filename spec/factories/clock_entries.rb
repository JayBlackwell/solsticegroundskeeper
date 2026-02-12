FactoryBot.define do
  factory :clock_entry do
    employee { nil }
    clock_in { "2026-02-11 10:47:22" }
    clock_out { "2026-02-11 10:47:22" }
    break_start { "2026-02-11 10:47:22" }
    break_end { "2026-02-11 10:47:22" }
    notes { "MyText" }
    deleted_at { "2026-02-11 10:47:22" }
  end
end
