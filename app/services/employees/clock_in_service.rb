# frozen_string_literal: true

module Employees
  class ClockInService < BaseService
    def initialize(employee:, job_id: nil)
      @employee = employee
      @job_id = job_id
    end

    def call
      # Check if already clocked in
      if @employee.clocked_in?
        return failure(
          error: "Employee is already clocked in",
          data: { employee: @employee }
        )
      end

      # Check if employee is active
      unless @employee.active?
        return failure(
          error: "Only active employees can clock in",
          data: { employee: @employee }
        )
      end

      # Find job if provided
      job = nil
      if @job_id.present?
        begin
          job = Job.find(@job_id)
        rescue ActiveRecord::RecordNotFound
          return failure(error: "Job not found")
        end
      end

      # Create time entry
      time_entry = TimeEntry.new(
        employee: @employee,
        job: job,
        clock_in: Time.current,
        entry_type: :regular
      )

      # Clock in employee
      if time_entry.save && @employee.clock_in(job: job)
        success(
          data: { employee: @employee, time_entry: time_entry },
          message: "Clocked in successfully"
        )
      else
        errors = [ @employee.errors.full_messages, time_entry.errors.full_messages ].flatten.join(", ")
        failure(
          error: errors.presence || "Failed to clock in",
          data: { employee: @employee }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to clock in: #{e.message}",
        data: { employee: @employee }
      )
    end
  end
end
