class ReportSchedule < ApplicationRecord
  # Associations
  belongs_to :report

  # Validations
  validates :report_id, presence: true
  validates :frequency, presence: true, length: { maximum: 20 }
  validates :day_of_week, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 6 }, allow_nil: true
  validates :day_of_month, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 31 }, allow_nil: true

  # Scopes
  scope :active, -> { where(is_active: true) }
  scope :by_frequency, ->(frequency) { where(frequency: frequency) }
  scope :daily, -> { where(frequency: "daily") }
  scope :weekly, -> { where(frequency: "weekly") }
  scope :monthly, -> { where(frequency: "monthly") }
  scope :due_to_run, -> { where("next_run_at <= ?", Time.current).active }
  scope :ordered, -> { order(next_run_at: :asc) }

  # Instance methods
  def activate!
    update(is_active: true)
  end

  def deactivate!
    update(is_active: false)
  end

  def calculate_next_run
    return nil unless time_of_day

    base_time = Time.current.change(hour: time_of_day.hour, min: time_of_day.min, sec: 0)

    case frequency
    when "daily"
      base_time > Time.current ? base_time : base_time + 1.day
    when "weekly"
      return nil unless day_of_week
      days_ahead = ((day_of_week - Date.current.wday) % 7)
      days_ahead = 7 if days_ahead.zero? && base_time <= Time.current
      base_time + days_ahead.days
    when "monthly"
      return nil unless day_of_month
      next_month = base_time.month == Time.current.month && base_time <= Time.current ? base_time + 1.month : base_time
      next_month.change(day: [ day_of_month, next_month.end_of_month.day ].min)
    else
      nil
    end
  end

  def update_next_run!
    next_run = calculate_next_run
    update(next_run_at: next_run) if next_run
  end

  def mark_as_run!
    update(last_run_at: Time.current)
    update_next_run!
  end

  def overdue?
    next_run_at.present? && next_run_at < Time.current && is_active?
  end
end
