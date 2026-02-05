class OvertimeRule < ApplicationRecord
  # Associations
  belongs_to :employee

  # Validations
  validates :employee_id, presence: true, uniqueness: true
  validates :weekly_overtime_threshold, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :weekly_overtime_multiplier, presence: true, numericality: { greater_than_or_equal_to: 1.0 }
  validates :daily_overtime_threshold, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :daily_overtime_multiplier, presence: true, numericality: { greater_than_or_equal_to: 1.0 }
  validates :saturday_multiplier, presence: true, numericality: { greater_than_or_equal_to: 1.0 }
  validates :sunday_multiplier, presence: true, numericality: { greater_than_or_equal_to: 1.0 }
  validates :double_time_threshold, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :double_time_multiplier, numericality: { greater_than_or_equal_to: 1.0 }
  validates :lunch_deduction_minutes, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :with_auto_lunch_deduction, -> { where(auto_deduct_lunch: true) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }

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

  def calculate_overtime_hours(regular_hours, worked_hours, day_of_week)
    return 0 if worked_hours <= regular_hours

    overtime_hours = worked_hours - regular_hours
    multiplier = 1.0

    # Apply day-specific multipliers
    case day_of_week
    when 0 # Sunday
      multiplier = sunday_multiplier
    when 6 # Saturday
      multiplier = saturday_multiplier
    else
      # Check for daily overtime
      if daily_overtime_threshold && worked_hours > daily_overtime_threshold
        multiplier = daily_overtime_multiplier
      end
    end

    # Check for double-time threshold
    if double_time_threshold && worked_hours > double_time_threshold
      multiplier = double_time_multiplier
    end

    overtime_hours * multiplier
  end

  def apply_lunch_deduction?(hours_worked)
    auto_deduct_lunch && hours_worked >= 5.0
  end
end
