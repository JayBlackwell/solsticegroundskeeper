# frozen_string_literal: true

module Employees
  class ClockOutService < BaseService
    def initialize(employee:)
      @employee = employee
    end

    def call
      # Check if employee is clocked in
      unless @employee.clocked_in?
        return failure(
          error: "Employee is not clocked in",
          data: { employee: @employee }
        )
      end

      # Find active time entry
      time_entry = @employee.time_entries.where(clock_out_at: nil).order(created_at: :desc).first

      unless time_entry
        return failure(
          error: "No active time entry found",
          data: { employee: @employee }
        )
      end

      # Clock out
      time_entry.clock_out_at = Time.current

      # Calculate duration in minutes
      if time_entry.clock_in_at
        duration = time_entry.clock_out_at - time_entry.clock_in_at
        time_entry.duration_minutes = (duration / 60).round
      end

      if time_entry.save && @employee.clock_out
        success(
          data: { employee: @employee, time_entry: time_entry },
          message: "Clocked out successfully"
        )
      else
        errors = [ @employee.errors.full_messages, time_entry.errors.full_messages ].flatten.join(", ")
        failure(
          error: errors.presence || "Failed to clock out",
          data: { employee: @employee }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to clock out: #{e.message}",
        data: { employee: @employee }
      )
    end
  end
end
