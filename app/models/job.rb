class Job < ApplicationRecord
  # Associations
  belongs_to :task
  belongs_to :assigned_to, class_name: "Employee", foreign_key: :employee_id, optional: true
  belongs_to :assigned_by, class_name: "Employee", foreign_key: :assigned_by_id, optional: true
  has_many :time_entries, dependent: :nullify
  has_many :job_equipment, dependent: :destroy
  has_many :equipment_items, through: :job_equipment, source: :equipment
  has_one :employee_with_current_job, class_name: "Employee", foreign_key: :current_job_id, dependent: :nullify

  # Validations
  validates :task_id, presence: true
  validates :job_date, presence: true
  validates :estimated_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :actual_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :sequence_order, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :priority, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :status, presence: true, length: { maximum: 20 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_date, ->(date) { where(job_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(job_date: start_date..end_date) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }
  scope :for_task, ->(task_id) { where(task_id: task_id) }
  scope :by_status, ->(status) { where(status: status) }
  scope :pending, -> { where(status: "pending") }
  scope :in_progress, -> { where(status: "in_progress") }
  scope :completed, -> { where(status: "completed") }
  scope :not_completed, -> { where.not(status: "completed") }
  scope :assigned, -> { where.not(employee_id: nil) }
  scope :unassigned, -> { where(employee_id: nil) }
  scope :high_priority, -> { where("priority >= ?", 3) }
  scope :overtime_excluded, -> { where(exclude_from_overtime: true) }
  scope :ordered_by_sequence, -> { order(sequence_order: :asc, priority: :desc) }
  scope :ordered_by_date, -> { order(job_date: :desc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def complete!
    update(status: "completed", completed_at: Time.current)
  end

  def start!
    update(status: "in_progress")
  end

  def completed?
    status == "completed"
  end

  def in_progress?
    status == "in_progress"
  end

  def pending?
    status == "pending"
  end

  def paused?
    status == "paused"
  end

  def cancelled?
    status == "cancelled"
  end

  def overdue?
    !completed? && job_date < Date.current
  end

  def total_time_worked
    time_entries.sum(:duration_minutes) / 60.0
  end
end
