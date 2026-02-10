# frozen_string_literal: true

module Reporting
  class GenerateEquipmentUtilizationReportService < BaseService
    def initialize(start_date:, end_date:, equipment_ids: nil)
      @start_date = start_date
      @end_date = end_date
      @equipment_ids = equipment_ids
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      generate_report
      success(data: @report_data)
    rescue StandardError => e
      failure(error: "Failed to generate equipment utilization report: #{e.message}")
    end

    private

    def validate_inputs
      if @start_date.blank? || @end_date.blank?
        @error = "Start date and end date are required"
        return
      end

      if @start_date > @end_date
        @error = "Start date must be before end date"
      end
    end

    def generate_report
      @report_data = {
        start_date: @start_date,
        end_date: @end_date,
        equipment_breakdown: equipment_breakdown,
        hour_readings: hour_readings_data,
        fuel_consumption: fuel_consumption_data,
        total_stats: calculate_total_stats
      }
    end

    def equipment_breakdown
      equipment_list = fetch_equipment
      equipment_list.map do |equipment|
        {
          equipment: equipment,
          hours_used: hours_used_in_period(equipment),
          fuel_consumed: fuel_consumed_in_period(equipment),
          fuel_efficiency: calculate_fuel_efficiency(equipment),
          job_count: job_count_for_equipment(equipment)
        }
      end.sort_by { |data| -data[:hours_used] }
    end

    def fetch_equipment
      query = Equipment.where(is_active: true)
      # Filter out empty strings from equipment_ids array before applying filter
      if @equipment_ids.present? && @equipment_ids.any?(&:present?)
        query = query.where(id: @equipment_ids.reject(&:blank?))
      end
      query
    end

    def hours_used_in_period(equipment)
      readings = EquipmentHourReading.where(equipment: equipment)
                                     .where(reading_date: @start_date..@end_date)
                                     .order(:reading_date)

      return 0 if readings.count < 2

      (readings.last.hour_reading - readings.first.hour_reading).round(2)
    end

    def fuel_consumed_in_period(equipment)
      FuelEntry.where(equipment: equipment)
               .where(fill_date: @start_date..@end_date)
               .sum(:gallons)
               .round(2)
    end

    def calculate_fuel_efficiency(equipment)
      hours = hours_used_in_period(equipment)
      fuel = fuel_consumed_in_period(equipment)

      return 0 if fuel.zero? || hours.zero?

      (hours / fuel).round(2) # Hours per gallon
    end

    def job_count_for_equipment(equipment)
      JobEquipment.joins(:job)
                  .where(equipment: equipment)
                  .where(jobs: { job_date: @start_date..@end_date })
                  .count
    end

    def hour_readings_data
      query = EquipmentHourReading.includes(:equipment, :recorded_by)
                                  .where(reading_date: @start_date..@end_date)
                                  .order(reading_date: :desc)

      # Filter out empty strings from equipment_ids array before applying filter
      if @equipment_ids.present? && @equipment_ids.any?(&:present?)
        query = query.where(equipment_id: @equipment_ids.reject(&:blank?))
      end
      query.limit(100)
    end

    def fuel_consumption_data
      query = FuelEntry.includes(:equipment, :recorded_by)
                       .where(fill_date: @start_date..@end_date)
                       .order(fill_date: :desc)

      # Filter out empty strings from equipment_ids array before applying filter
      if @equipment_ids.present? && @equipment_ids.any?(&:present?)
        query = query.where(equipment_id: @equipment_ids.reject(&:blank?))
      end
      query.limit(100)
    end

    def calculate_total_stats
      equipment_list = fetch_equipment
      {
        total_equipment: equipment_list.count,
        total_hours: equipment_list.sum { |e| hours_used_in_period(e) }.round(2),
        total_fuel: equipment_list.sum { |e| fuel_consumed_in_period(e) }.round(2),
        total_fuel_cost: FuelEntry.where(equipment: equipment_list)
                                  .where(fill_date: @start_date..@end_date)
                                  .sum(:total_cost)
                                  .round(2)
      }
    end
  end
end
