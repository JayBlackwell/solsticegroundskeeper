# frozen_string_literal: true

class GrowingDegreeDaysController < ApplicationController
  def index
    @base_temperature = params[:base_temperature]&.to_f || 50.0
    @start_date = params[:start_date]&.to_date || Date.current.beginning_of_year
    @end_date = params[:end_date]&.to_date || Date.current

    @pagy, @gdd_records = pagy(
      GrowingDegreeDay.includes(:weather_data)
                      .where(gdd_date: @start_date..@end_date)
                      .where(base_temperature_f: @base_temperature)
                      .ordered,
      items: 100
    )

    if @gdd_records.any?
      @current_cumulative = @gdd_records.last.cumulative_gdd || 0
      @total_daily_gdd = @gdd_records.sum(:daily_gdd).round(2)
      @avg_daily_gdd = (@total_daily_gdd / @gdd_records.count).round(2)
    else
      @current_cumulative = 0
      @total_daily_gdd = 0
      @avg_daily_gdd = 0
    end
  end

  def calculate
    base_temperature = params[:base_temperature]&.to_f || 50.0
    start_date = params[:start_date]&.to_date || Date.current.beginning_of_year
    end_date = params[:end_date]&.to_date || Date.current

    result = Measurements::CalculateGddService.call(
      start_date: start_date,
      end_date: end_date,
      base_temperature: base_temperature
    )

    if result.success?
      redirect_to growing_degree_days_path(
        base_temperature: base_temperature,
        start_date: start_date,
        end_date: end_date
      ), notice: "GDD calculations updated successfully. #{result.data[:records_created]} records created/updated."
    else
      redirect_to growing_degree_days_path, alert: result.error
    end
  end

  def dashboard
    @base_temperature = params[:base_temperature]&.to_f || 50.0
    @current_year = Date.current.year

    # Get current year GDD data
    @year_gdd = GrowingDegreeDay.where(gdd_date: Date.new(@current_year, 1, 1)..Date.current)
                                 .where(base_temperature_f: @base_temperature)
                                 .ordered

    @current_cumulative = @year_gdd.last&.cumulative_gdd || 0

    # Monthly breakdown
    @monthly_breakdown = calculate_monthly_breakdown(@current_year, @base_temperature)

    # Recent weather data
    @recent_weather = WeatherDatum.order(weather_date: :desc).limit(7)
  end

  private

  def calculate_monthly_breakdown(year, base_temp)
    (1..12).map do |month|
      month_start = Date.new(year, month, 1)
      month_end = month_start.end_of_month
      month_gdd = GrowingDegreeDay.where(gdd_date: month_start..month_end)
                                   .where(base_temperature_f: base_temp)
                                   .sum(:daily_gdd)

      {
        month: month_start.strftime("%B"),
        gdd: month_gdd.round(2)
      }
    end
  end
end
