class GrowingDegreeDay < ApplicationRecord
  # Associations
  belongs_to :weather_data, class_name: "WeatherDatum", foreign_key: :weather_data_id, optional: true

  # Validations
  validates :gdd_date, presence: true, uniqueness: { scope: :base_temperature_f }
  validates :base_temperature_f, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :daily_gdd, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :cumulative_gdd, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  scope :on_date, ->(date) { where(gdd_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(gdd_date: start_date..end_date) }
  scope :for_base_temp, ->(temp) { where(base_temperature_f: temp) }
  scope :ordered, -> { order(gdd_date: :asc) }

  # Class methods
  def self.calculate_cumulative_for_year(year, base_temp = 50.0)
    cumulative = 0
    where(gdd_date: Date.new(year, 1, 1)..Date.new(year, 12, 31))
      .where(base_temperature_f: base_temp)
      .ordered
      .each do |gdd|
        cumulative += gdd.daily_gdd || 0
        gdd.update(cumulative_gdd: cumulative)
      end
  end

  # Instance methods
  def update_cumulative
    previous_total = self.class
                         .where("gdd_date < ?", gdd_date)
                         .where(base_temperature_f: base_temperature_f)
                         .sum(:daily_gdd) || 0

    update(cumulative_gdd: previous_total + (daily_gdd || 0))
  end
end
