class EmployeeSchedule < ApplicationRecord
  # Associations
  belongs_to :employee

  # Validations
  validates :employee_id, presence: true
  validates :schedule_date, presence: true
  validates :day_of_week, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 6 }
  validates :employee_id, uniqueness: { scope: :schedule_date, message: "already has a schedule for this date" }
  validates :status, presence: true, length: { maximum: 20 }
  validates :scheduled_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }
  scope :on_date, ->(date) { where(schedule_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(schedule_date: start_date..end_date) }
  scope :for_day_of_week, ->(day) { where(day_of_week: day) }
  scope :by_status, ->(status) { where(status: status) }
  scope :scheduled, -> { where(status: "scheduled") }
  scope :completed, -> { where(status: "completed") }
  scope :cancelled, -> { where(status: "cancelled") }
  scope :split_shifts, -> { where(is_split_shift: true) }
  scope :ordered, -> { order(schedule_date: :asc, shift_start: :asc) }

  # Callbacks
  before_save :calculate_scheduled_hours

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def complete!
    update(status: "completed")
  end

  def cancel!
    update(status: "cancelled")
  end

  def calculate_scheduled_hours
    hours = 0

    if shift_start && shift_end
      duration = shift_end.hour + (shift_end.min / 60.0) - shift_start.hour - (shift_start.min / 60.0)
      hours += duration if duration > 0
    end

    if is_split_shift && split_shift_start && split_shift_end
      duration = split_shift_end.hour + (split_shift_end.min / 60.0) - split_shift_start.hour - (split_shift_start.min / 60.0)
      hours += duration if duration > 0
    end

    self.scheduled_hours = hours.round(2)
  end

  def shift_times
    return nil unless shift_start && shift_end
    "#{shift_start.strftime('%I:%M %p')} - #{shift_end.strftime('%I:%M %p')}"
  end

  def split_shift_times
    return nil unless is_split_shift && split_shift_start && split_shift_end
    "#{split_shift_start.strftime('%I:%M %p')} - #{split_shift_end.strftime('%I:%M %p')}"
  end

  def day_name
    Date::DAYNAMES[day_of_week]
  end
end
