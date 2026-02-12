# frozen_string_literal: true

class HocArea < ApplicationRecord
  # Associations
  has_many :hoc_readings, dependent: :destroy

  # Validations
  validates :name, presence: true, length: { maximum: 100 }
  validates :measurement_unit, presence: true, inclusion: { in: %w[inches millimeters] }
  validates :sort_order, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :ordered, -> { order(sort_order: :asc, name: :asc) }

  # Get the latest reading for this area
  def latest_reading
    hoc_readings.where(deleted_at: nil).order(reading_date: :desc).first
  end

  # Get reading for a specific date
  def reading_for_date(date)
    hoc_readings.where(deleted_at: nil).find_by(reading_date: date)
  end

  # Get all readings in a date range
  def readings_in_range(start_date, end_date)
    hoc_readings.where(deleted_at: nil)
                .where(reading_date: start_date..end_date)
                .order(reading_date: :desc)
  end
end
