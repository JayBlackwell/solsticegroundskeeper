# frozen_string_literal: true

module Workboard
  class CompleteJobService < BaseService
    def initialize(job:, employee:, completion_notes: nil)
      @job = job
      @employee = employee
      @completion_notes = completion_notes
    end

    def call
      return failure(error: "Employee not found") unless @employee

      # Check if job can be completed
      unless @job.in_progress? || @job.paused?
        return failure(error: "Job must be in progress to be completed")
      end

      # Find active time entry and clock out
      active_time_entry = @employee.time_entries
                                   .where(job: @job, clock_out: nil)
                                   .order(created_at: :desc)
                                   .first

      if active_time_entry
        active_time_entry.clock_out = Time.current
        active_time_entry.save
      end

      # Update job status
      @job.status = :completed
      @job.completed_at = Time.current
      @job.completion_notes = @completion_notes if @completion_notes.present?

      if @job.save
        # Clear employee's current job
        @employee.update(current_job: nil) if @employee.current_job_id == @job.id

        success(
          data: { job: @job, time_entry: active_time_entry },
          message: "Job completed successfully"
        )
      else
        failure(error: @job.errors.full_messages.join(", "), data: { job: @job })
      end
    rescue StandardError => e
      failure(error: "Failed to complete job: #{e.message}", data: { job: @job })
    end
  end
end
