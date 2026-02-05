class EquipmentHourReading < ApplicationRecord
  # Associations
  belongs_to :equipment
  belongs_to :recorded_by, class_name: "User", foreign_key: :recorded_by_id, optional: true

  # Validations
  validates :equipment_id, presence: true
  validates :hour_reading, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :reading_date, presence: true
  validates :source, length: { maximum: 20 }

  # Scopes
  scope :for_equipment, ->(equipment_id) { where(equipment_id: equipment_id) }
  scope :on_date, ->(date) { where("DATE(reading_date) = ?", date) }
  scope :between_dates, ->(start_date, end_date) { where(reading_date: start_date..end_date) }
  scope :by_source, ->(source) { where(source: source) }
  scope :manual_entries, -> { where(source: "manual") }
  scope :automatic_entries, -> { where(source: "automatic") }
  scope :ordered, -> { order(reading_date: :desc) }
  scope :latest_first, -> { order(reading_date: :desc, created_at: :desc) }

  # Callbacks
  after_create :update_equipment_hours

  # Instance methods
  def manual?
    source == "manual"
  end

  def automatic?
    source == "automatic"
  end

  private

  def update_equipment_hours
    equipment.update_current_hours(hour_reading)
  end
end
