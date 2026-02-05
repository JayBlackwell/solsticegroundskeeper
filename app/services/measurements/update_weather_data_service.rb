# frozen_string_literal: true

module Measurements
  class UpdateWeatherDataService < BaseService
    def initialize(weather_datum:, weather_data_params:, updated_by:)
      @weather_datum = weather_datum
      @weather_data_params = weather_data_params
      @updated_by = updated_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      update_weather_data
      recalculate_gdd
      success(data: { weather_datum: @weather_datum })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message)
    rescue StandardError => e
      failure(error: "Failed to update weather data: #{e.message}")
    end

    private

    def validate_inputs
      if @weather_datum.blank?
        @error = "Weather datum is required"
        return
      end

      if @weather_data_params.blank?
        @error = "Weather data parameters are required"
        return
      end

      if @updated_by.blank?
        @error = "Updater is required"
        return
      end

      unless @updated_by.is_a?(User)
        @error = "Updater must be a User"
      end
    end

    def update_weather_data
      @weather_datum.assign_attributes(@weather_data_params)
      @weather_datum.save!
    end

    def recalculate_gdd
      return unless @weather_datum.temp_avg_f.present?

      base_temps = [ 32.0, 40.0, 50.0 ]

      base_temps.each do |base_temp|
        daily_gdd = @weather_datum.calculate_gdd(base_temp)

        gdd_record = GrowingDegreeDay.find_or_initialize_by(
          gdd_date: @weather_datum.weather_date,
          base_temperature_f: base_temp
        )

        gdd_record.weather_data = @weather_datum
        gdd_record.daily_gdd = daily_gdd
        gdd_record.save!

        # Update cumulative for this record and all future records
        gdd_record.update_cumulative
        update_future_cumulatives(gdd_record)
      end
    end

    def update_future_cumulatives(gdd_record)
      GrowingDegreeDay.where("gdd_date > ?", gdd_record.gdd_date)
                      .where(base_temperature_f: gdd_record.base_temperature_f)
                      .ordered
                      .each(&:update_cumulative)
    end
  end
end
