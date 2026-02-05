# frozen_string_literal: true

class WeatherDataController < ApplicationController
  before_action :set_weather_datum, only: [ :show, :edit, :update, :destroy ]

  def index
    @pagy, @weather_data = pagy(
      WeatherDatum.includes(:recorded_by).ordered,
      items: 30
    )

    @weather_summary = {
      total_entries: WeatherDatum.count,
      avg_temp_7_days: calculate_avg_temp(7),
      avg_temp_30_days: calculate_avg_temp(30),
      total_precipitation_30_days: calculate_total_precipitation(30)
    }
  end

  def show
    @gdd_record = @weather_datum.growing_degree_day
  end

  def new
    @weather_datum = WeatherDatum.new(weather_date: Date.current)
  end

  def create
    result = Measurements::CreateWeatherDataService.call(
      weather_data_params: weather_data_params,
      recorded_by: current_user
    )

    if result.success?
      redirect_to weather_data_path(result.data[:weather_datum]), notice: "Weather data created successfully."
    else
      @weather_datum = result.data[:weather_datum]
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @weather_datum
  end

  def update
    authorize @weather_datum

    result = Measurements::UpdateWeatherDataService.call(
      weather_datum: @weather_datum,
      weather_data_params: weather_data_params,
      updated_by: current_user
    )

    if result.success?
      redirect_to weather_data_path(@weather_datum), notice: "Weather data updated successfully."
    else
      flash.now[:alert] = result.error
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @weather_datum

    if @weather_datum.destroy
      redirect_to weather_data_index_path, notice: "Weather data deleted successfully."
    else
      redirect_to weather_data_index_path, alert: "Failed to delete weather data."
    end
  end

  private

  def set_weather_datum
    @weather_datum = WeatherDatum.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to weather_data_index_path, alert: "Weather data not found."
  end

  def weather_data_params
    params.require(:weather_datum).permit(
      :weather_date,
      :temp_high_f,
      :temp_low_f,
      :precipitation_inches,
      :humidity_avg_percent,
      :wind_speed_avg_mph,
      :wind_speed_max_mph,
      :data_source,
      :notes
    )
  end

  def calculate_avg_temp(days)
    data = WeatherDatum.where("weather_date >= ?", days.days.ago)
    return 0 if data.empty?

    data.average(:temp_avg_f).to_f.round(1)
  end

  def calculate_total_precipitation(days)
    WeatherDatum.where("weather_date >= ?", days.days.ago)
                .sum(:precipitation_inches)
                .to_f
                .round(2)
  end
end
