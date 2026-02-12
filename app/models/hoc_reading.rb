# frozen_string_literal: true

class HocReading < ApplicationRecord
  # Associations
  belongs_to :hoc_area

  # Validations
  validates :reading_date, presence: true
  validates :measurement, presence: true, numericality: { greater_than: 0, less_than: 100 }
  validates :hoc_area_id, uniqueness: { scope: :reading_date, message: "already has a reading for this date" }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_date, ->(date) { where(reading_date: date) }
  scope :ordered, -> { order(reading_date: :desc) }
  scope :recent, ->(limit = 10) { ordered.limit(limit) }

  # Format measurement with unit
  def formatted_measurement
    unit = hoc_area.measurement_unit == "inches" ? "in" : "mm"
    "#{measurement} #{unit}"
  end
end
