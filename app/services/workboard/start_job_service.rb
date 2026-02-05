# frozen_string_literal: true

module Workboard
  class StartJobService < BaseService
    def initialize(job:, employee:)
      @job = job
      @employee = employee
    end

    def call
      return failure(error: "Employee not found") unless @employee

      # Check if job can be started
      unless @job.pending? || @job.paused?
        return failure(error: "Job cannot be started in current status: #{@job.status}")
      end

      # Update job status
      @job.status = :in_progress
      @job.started_at = Time.current if @job.started_at.nil?

      # Create time entry for clock-in
      time_entry = TimeEntry.new(
        employee: @employee,
        job: @job,
        clock_in: Time.current,
        entry_type: :regular
      )

      if @job.save && time_entry.save
        # Update employee's current job
        @employee.update(current_job: @job)

        success(
          data: { job: @job, time_entry: time_entry },
          message: "Job started successfully"
        )
      else
        errors = [ @job.errors.full_messages, time_entry.errors.full_messages ].flatten.join(", ")
        failure(error: errors, data: { job: @job })
      end
    rescue StandardError => e
      failure(error: "Failed to start job: #{e.message}", data: { job: @job })
    end
  end
end
