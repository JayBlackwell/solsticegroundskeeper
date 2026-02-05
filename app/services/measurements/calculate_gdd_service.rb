# frozen_string_literal: true

module Measurements
  class CalculateGddService < BaseService
    def initialize(start_date:, end_date:, base_temperature: 50.0)
      @start_date = start_date
      @end_date = end_date
      @base_temperature = base_temperature
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      calculate_gdd_records
      update_all_cumulatives
      success(data: { records_created: @records_created, records_updated: @records_updated })
    rescue StandardError => e
      failure(error: "Failed to calculate GDD: #{e.message}")
    end

    private

    def validate_inputs
      if @start_date.blank? || @end_date.blank?
        @error = "Start date and end date are required"
        return
      end

      if @start_date > @end_date
        @error = "Start date must be before end date"
        return
      end

      if @base_temperature.blank? || @base_temperature < 0
        @error = "Base temperature must be a positive number"
      end
    end

    def calculate_gdd_records
      @records_created = 0
      @records_updated = 0

      weather_data = WeatherDatum.where(weather_date: @start_date..@end_date)
                                  .where.not(temp_avg_f: nil)

      weather_data.each do |weather|
        daily_gdd = weather.calculate_gdd(@base_temperature)

        gdd_record = GrowingDegreeDay.find_or_initialize_by(
          gdd_date: weather.weather_date,
          base_temperature_f: @base_temperature
        )

        if gdd_record.new_record?
          @records_created += 1
        else
          @records_updated += 1
        end

        gdd_record.weather_data = weather
        gdd_record.daily_gdd = daily_gdd
        gdd_record.save!
      end
    end

    def update_all_cumulatives
      cumulative = 0

      GrowingDegreeDay.where(gdd_date: @start_date..@end_date)
                      .where(base_temperature_f: @base_temperature)
                      .ordered
                      .each do |gdd|
        # Get cumulative from before start date
        if gdd.gdd_date == @start_date
          previous_total = GrowingDegreeDay.where("gdd_date < ?", @start_date)
                                           .where(base_temperature_f: @base_temperature)
                                           .sum(:daily_gdd) || 0
          cumulative = previous_total
        end

        cumulative += gdd.daily_gdd || 0
        gdd.update_column(:cumulative_gdd, cumulative.round(4))
      end
    end
  end
end
