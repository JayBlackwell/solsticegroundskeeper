class JobEquipment < ApplicationRecord
  self.table_name = "job_equipment"

  # Associations
  belongs_to :job
  belongs_to :equipment
  belongs_to :assigned_by, class_name: "User", foreign_key: :assigned_by_id, optional: true

  # Validations
  validates :job_id, presence: true
  validates :equipment_id, presence: true
  validates :job_id, uniqueness: { scope: :equipment_id, message: "already has this equipment assigned" }
  validates :starting_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :ending_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :hours_used, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  scope :for_job, ->(job_id) { where(job_id: job_id) }
  scope :for_equipment, ->(equipment_id) { where(equipment_id: equipment_id) }
  scope :with_hours_tracked, -> { where.not(starting_hours: nil, ending_hours: nil) }
  scope :ordered, -> { order(assigned_at: :desc) }

  # Callbacks
  before_save :calculate_hours_used

  # Instance methods
  def calculate_hours_used
    return unless starting_hours && ending_hours

    self.hours_used = (ending_hours - starting_hours).round(2)
  end

  def record_ending_hours(hours)
    update(ending_hours: hours)
  end

  def hours_tracked?
    starting_hours.present? && ending_hours.present?
  end
end
