class ShiftTemplate < ApplicationRecord
  # Associations
  belongs_to :employee, optional: true

  # Validations
  validates :name, presence: true, length: { maximum: 100 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }
  scope :global, -> { where(employee_id: nil) }
  scope :ordered, -> { order(name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end

  def activate!
    update(is_active: true)
  end

  def deactivate!
    update(is_active: false)
  end

  def shift_for_day(day_of_week)
    case day_of_week
    when 0, "sunday"
      return nil if sunday_off
      { start: sunday_start, end: sunday_end }
    when 1, "monday"
      return nil if monday_off
      { start: monday_start, end: monday_end }
    when 2, "tuesday"
      return nil if tuesday_off
      { start: tuesday_start, end: tuesday_end }
    when 3, "wednesday"
      return nil if wednesday_off
      { start: wednesday_start, end: wednesday_end }
    when 4, "thursday"
      return nil if thursday_off
      { start: thursday_start, end: thursday_end }
    when 5, "friday"
      return nil if friday_off
      { start: friday_start, end: friday_end }
    when 6, "saturday"
      return nil if saturday_off
      { start: saturday_start, end: saturday_end }
    end
  end

  def working_days
    days = []
    days << "Sunday" unless sunday_off
    days << "Monday" unless monday_off
    days << "Tuesday" unless tuesday_off
    days << "Wednesday" unless wednesday_off
    days << "Thursday" unless thursday_off
    days << "Friday" unless friday_off
    days << "Saturday" unless saturday_off
    days
  end

  def total_weekly_hours
    hours = 0
    (0..6).each do |day|
      shift = shift_for_day(day)
      if shift && shift[:start] && shift[:end]
        duration = shift[:end].hour + (shift[:end].min / 60.0) - shift[:start].hour - (shift[:start].min / 60.0)
        hours += duration if duration > 0
      end
    end
    hours.round(2)
  end

  def apply_to_week(start_date)
    schedules = []
    (0..6).each do |day_offset|
      date = start_date + day_offset.days
      day_of_week = date.wday
      shift = shift_for_day(day_of_week)

      next unless shift && shift[:start] && shift[:end]

      schedules << {
        schedule_date: date,
        day_of_week: day_of_week,
        shift_start: shift[:start],
        shift_end: shift[:end]
      }
    end
    schedules
  end
end
