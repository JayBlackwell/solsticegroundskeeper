class TimeEntry < ApplicationRecord
  # Associations
  belongs_to :employee
  belongs_to :job, optional: true

  # Validations
  validates :employee_id, presence: true
  validates :clock_in_at, presence: true
  validates :duration_minutes, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :break_minutes, numericality: { greater_than_or_equal_to: 0 }
  validates :entry_method, length: { maximum: 20 }, allow_blank: true
  validates :clock_in_latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :clock_in_longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true
  validates :clock_out_latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :clock_out_longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }
  scope :for_job, ->(job_id) { where(job_id: job_id) }
  scope :on_date, ->(date) { where("DATE(clock_in_at) = ?", date) }
  scope :between_dates, ->(start_date, end_date) { where(clock_in_at: start_date.beginning_of_day..end_date.end_of_day) }
  scope :open_entries, -> { where(clock_out_at: nil) }
  scope :closed_entries, -> { where.not(clock_out_at: nil) }
  scope :with_lunch_deducted, -> { where(lunch_deducted: true) }
  scope :by_entry_method, ->(method) { where(entry_method: method) }
  scope :ordered_by_clock_in, -> { order(clock_in_at: :desc) }

  # Callbacks
  before_save :calculate_duration

  # Instance methods
  def clocked_out?
    clock_out_at.present?
  end

  def calculate_duration
    return unless clock_out_at.present?

    total_minutes = ((clock_out_at - clock_in_at) / 60).round
    self.duration_minutes = total_minutes - break_minutes
  end

  def net_hours
    return nil unless duration_minutes
    (duration_minutes / 60.0).round(2)
  end

  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end
end
