class WeatherDatum < ApplicationRecord
  # Associations
  belongs_to :recorded_by, class_name: "User", foreign_key: :recorded_by_id, optional: true
  has_one :growing_degree_day, foreign_key: :weather_data_id, dependent: :destroy

  # Validations
  validates :weather_date, presence: true, uniqueness: true
  validates :temp_high_f, numericality: { greater_than_or_equal_to: -100, less_than_or_equal_to: 150 }, allow_nil: true
  validates :temp_low_f, numericality: { greater_than_or_equal_to: -100, less_than_or_equal_to: 150 }, allow_nil: true
  validates :temp_avg_f, numericality: { greater_than_or_equal_to: -100, less_than_or_equal_to: 150 }, allow_nil: true
  validates :precipitation_inches, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :humidity_avg_percent, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true
  validates :wind_speed_avg_mph, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :wind_speed_max_mph, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :data_source, length: { maximum: 50 }

  # Scopes
  scope :on_date, ->(date) { where(weather_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(weather_date: start_date..end_date) }
  scope :by_source, ->(source) { where(data_source: source) }
  scope :manual_entries, -> { where(data_source: "manual") }
  scope :api_entries, -> { where(data_source: "api") }
  scope :with_precipitation, -> { where("precipitation_inches > 0") }
  scope :ordered, -> { order(weather_date: :desc) }

  # Callbacks
  before_save :calculate_avg_temperature

  # Instance methods
  def calculate_avg_temperature
    if temp_high_f.present? && temp_low_f.present?
      self.temp_avg_f = ((temp_high_f + temp_low_f) / 2.0).round(2)
    end
  end

  def had_precipitation?
    precipitation_inches.present? && precipitation_inches > 0
  end

  def temperature_range
    return nil unless temp_high_f && temp_low_f
    temp_high_f - temp_low_f
  end

  def calculate_gdd(base_temp = 50.0)
    return nil unless temp_avg_f

    daily_gdd = [ temp_avg_f - base_temp, 0 ].max
    daily_gdd.round(4)
  end
end
