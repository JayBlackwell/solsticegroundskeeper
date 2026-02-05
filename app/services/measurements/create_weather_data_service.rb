# frozen_string_literal: true

module Measurements
  class CreateWeatherDataService < BaseService
    def initialize(weather_data_params:, recorded_by:)
      @weather_data_params = weather_data_params
      @recorded_by = recorded_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      create_weather_data
      calculate_and_create_gdd
      success(data: { weather_datum: @weather_datum })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message, data: { weather_datum: @weather_datum })
    rescue StandardError => e
      failure(error: "Failed to create weather data: #{e.message}", data: { weather_datum: @weather_datum })
    end

    private

    def validate_inputs
      if @weather_data_params.blank?
        @error = "Weather data parameters are required"
        return
      end

      if @recorded_by.blank?
        @error = "Recorder is required"
        return
      end

      unless @recorded_by.is_a?(User)
        @error = "Recorder must be a User"
      end
    end

    def create_weather_data
      @weather_datum = WeatherDatum.new(@weather_data_params)
      @weather_datum.recorded_by = @recorded_by
      @weather_datum.data_source ||= "manual"
      @weather_datum.save!
    end

    def calculate_and_create_gdd
      # Only calculate GDD if we have temperature data
      return unless @weather_datum.temp_avg_f.present?

      base_temps = [ 32.0, 40.0, 50.0 ] # Common base temperatures

      base_temps.each do |base_temp|
        daily_gdd = @weather_datum.calculate_gdd(base_temp)

        gdd_record = GrowingDegreeDay.find_or_initialize_by(
          gdd_date: @weather_datum.weather_date,
          base_temperature_f: base_temp
        )

        gdd_record.weather_data = @weather_datum
        gdd_record.daily_gdd = daily_gdd
        gdd_record.save!

        # Update cumulative GDD
        gdd_record.update_cumulative
      end
    end
  end
end
