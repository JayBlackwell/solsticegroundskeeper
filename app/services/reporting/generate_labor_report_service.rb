# frozen_string_literal: true

module Reporting
  class GenerateLaborReportService < BaseService
    def initialize(start_date:, end_date:, employee_ids: nil)
      @start_date = start_date
      @end_date = end_date
      @employee_ids = employee_ids
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      generate_report
      success(data: @report_data)
    rescue StandardError => e
      failure(error: "Failed to generate labor report: #{e.message}")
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
      time_entries = fetch_time_entries

      @report_data = {
        start_date: @start_date,
        end_date: @end_date,
        total_hours: calculate_total_hours(time_entries),
        total_employees: time_entries.pluck(:employee_id).uniq.count,
        employee_breakdown: employee_breakdown(time_entries),
        daily_breakdown: daily_breakdown(time_entries),
        summary: {
          regular_hours: calculate_regular_hours(time_entries),
          overtime_hours: calculate_overtime_hours(time_entries),
          total_labor_cost: calculate_labor_cost(time_entries)
        }
      }
    end

    def fetch_time_entries
      query = TimeEntry.includes(:employee, :job)
                       .where(clock_in_at: @start_date.beginning_of_day..@end_date.end_of_day)
                       .where.not(clock_out_at: nil)

      # Filter out empty strings from employee_ids array before applying filter
      if @employee_ids.present? && @employee_ids.any?(&:present?)
        query = query.where(employee_id: @employee_ids.reject(&:blank?))
      end
      query
    end

    def calculate_total_hours(time_entries)
      time_entries.sum { |entry| entry.duration_minutes.to_f / 60.0 }.round(2)
    end

    def calculate_regular_hours(time_entries)
      # For now, assume regular hours up to 40/week or 8/day
      time_entries.sum do |entry|
        hours = entry.duration_minutes.to_f / 60.0
        [ hours, 8.0 ].min
      end.round(2)
    end

    def calculate_overtime_hours(time_entries)
      # Simplified overtime calculation
      total = calculate_total_hours(time_entries)
      regular = calculate_regular_hours(time_entries)
      (total - regular).round(2)
    end

    def calculate_labor_cost(time_entries)
      time_entries.sum do |entry|
        hours = entry.duration_minutes.to_f / 60.0
        wage = entry.employee.hourly_wage || 0
        hours * wage
      end.round(2)
    end

    def employee_breakdown(time_entries)
      time_entries.group_by(&:employee).map do |employee, entries|
        hours = entries.sum { |e| e.duration_minutes.to_f / 60.0 }.round(2)
        {
          employee: employee,
          total_hours: hours,
          entry_count: entries.count,
          labor_cost: (hours * (employee.hourly_wage || 0)).round(2)
        }
      end.sort_by { |data| -data[:total_hours] }
    end

    def daily_breakdown(time_entries)
      time_entries.group_by { |e| e.clock_in_at.to_date }.map do |date, entries|
        {
          date: date,
          total_hours: entries.sum { |e| e.duration_minutes.to_f / 60.0 }.round(2),
          employee_count: entries.pluck(:employee_id).uniq.count,
          entry_count: entries.count
        }
      end.sort_by { |data| data[:date] }
    end
  end
end
