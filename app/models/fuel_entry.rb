class FuelEntry < ApplicationRecord
  # Associations
  belongs_to :equipment
  belongs_to :recorded_by, class_name: "User", foreign_key: :recorded_by_id, optional: true

  # Validations
  validates :equipment_id, presence: true
  validates :gallons, presence: true, numericality: { greater_than: 0 }
  validates :cost_per_gallon, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :total_cost, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :equipment_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :fill_date, presence: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_equipment, ->(equipment_id) { where(equipment_id: equipment_id) }
  scope :on_date, ->(date) { where("DATE(fill_date) = ?", date) }
  scope :between_dates, ->(start_date, end_date) { where(fill_date: start_date..end_date) }
  scope :ordered, -> { order(fill_date: :desc) }
  scope :latest_first, -> { order(fill_date: :desc, created_at: :desc) }
  scope :with_cost, -> { where.not(cost_per_gallon: nil) }

  # Callbacks
  before_save :calculate_total_cost

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def calculate_total_cost
    return unless gallons && cost_per_gallon
    self.total_cost = gallons * cost_per_gallon
  end

  def cost_per_hour
    return nil unless total_cost && equipment_hours && equipment_hours > 0
    (total_cost / equipment_hours).round(2)
  end

  def efficiency_gallons_per_hour
    return nil unless gallons && equipment_hours && equipment_hours > 0
    (gallons / equipment_hours).round(2)
  end
end
