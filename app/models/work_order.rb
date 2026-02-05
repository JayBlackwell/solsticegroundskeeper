class WorkOrder < ApplicationRecord
  # Associations
  belongs_to :equipment
  belongs_to :assigned_to, class_name: "Employee", foreign_key: :assigned_to_id, optional: true
  belongs_to :created_by, class_name: "User", foreign_key: :created_by_id, optional: true
  has_many :work_order_parts, dependent: :destroy
  has_many :inventory_items, through: :work_order_parts

  # Validations
  validates :equipment_id, presence: true
  validates :work_order_number, presence: true, uniqueness: true, length: { maximum: 50 }
  validates :title, presence: true, length: { maximum: 200 }
  validates :priority, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 5 }
  validates :estimated_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :actual_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :labor_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :parts_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :total_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :equipment_hours_at_completion, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :status, presence: true, length: { maximum: 20 }
  validates :work_order_type, presence: true, length: { maximum: 30 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_equipment, ->(equipment_id) { where(equipment_id: equipment_id) }
  scope :assigned_to, ->(employee_id) { where(assigned_to_id: employee_id) }
  scope :by_status, ->(status) { where(status: status) }
  scope :by_type, ->(type) { where(work_order_type: type) }
  scope :open, -> { where(status: "open") }
  scope :in_progress, -> { where(status: "in_progress") }
  scope :completed, -> { where(status: "completed") }
  scope :closed, -> { where(status: "closed") }
  scope :not_completed, -> { where.not(status: [ "completed", "closed" ]) }
  scope :scheduled_maintenance, -> { where(is_scheduled_maintenance: true) }
  scope :repairs, -> { where(work_order_type: "repair") }
  scope :preventive_maintenance, -> { where(work_order_type: "preventive_maintenance") }
  scope :overdue, -> { where("due_date < ? AND status NOT IN (?)", Date.current, [ "completed", "closed" ]) }
  scope :due_soon, -> { where("due_date BETWEEN ? AND ? AND status NOT IN (?)", Date.current, 7.days.from_now, [ "completed", "closed" ]) }
  scope :high_priority, -> { where("priority >= ?", 4) }
  scope :ordered_by_priority, -> { order(priority: :desc, due_date: :asc) }
  scope :ordered_by_date, -> { order(due_date: :asc) }

  # Callbacks
  before_save :calculate_total_cost

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def start!
    update(status: "in_progress", started_at: Time.current)
  end

  def complete!(completion_notes: nil, equipment_hours: nil)
    update(
      status: "completed",
      completed_at: Time.current,
      completion_notes: completion_notes,
      equipment_hours_at_completion: equipment_hours
    )
  end

  def close!
    update(status: "closed")
  end

  def reopen!
    update(status: "open", completed_at: nil)
  end

  def overdue?
    return false unless due_date
    !completed? && due_date < Date.current
  end

  def completed?
    [ "completed", "closed" ].include?(status)
  end

  def in_progress?
    status == "in_progress"
  end

  def calculate_total_cost
    self.total_cost = (labor_cost || 0) + (parts_cost || 0)
  end

  def add_part_cost(cost)
    self.parts_cost = (parts_cost || 0) + cost
    calculate_total_cost
    save
  end
end
