class SoilMoistureReading < ApplicationRecord
  # Associations
  belongs_to :recorded_by, class_name: "User", foreign_key: :recorded_by_id, optional: true

  # Validations
  validates :reading_date, presence: true
  validates :moisture_percentage, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }
  validates :location_name, length: { maximum: 200 }, allow_blank: true
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true
  validates :depth_inches, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :sensor_id, length: { maximum: 50 }, allow_blank: true

  # Scopes
  scope :on_date, ->(date) { where("DATE(reading_date) = ?", date) }
  scope :between_dates, ->(start_date, end_date) { where(reading_date: start_date..end_date) }
  scope :by_location, ->(location_name) { where(location_name: location_name) }
  scope :by_sensor, ->(sensor_id) { where(sensor_id: sensor_id) }
  scope :at_depth, ->(depth) { where(depth_inches: depth) }
  scope :low_moisture, ->(threshold = 30) { where("moisture_percentage < ?", threshold) }
  scope :high_moisture, ->(threshold = 70) { where("moisture_percentage > ?", threshold) }
  scope :ordered, -> { order(reading_date: :desc) }

  # Instance methods
  def moisture_level
    case moisture_percentage
    when 0...20
      "very_dry"
    when 20...40
      "dry"
    when 40...60
      "optimal"
    when 60...80
      "moist"
    else
      "saturated"
    end
  end

  def coordinates
    return nil unless latitude && longitude
    [ latitude, longitude ]
  end

  def location_description
    return location_name if location_name.present?
    return "#{latitude}, #{longitude}" if latitude && longitude
    "Unknown location"
  end
end
