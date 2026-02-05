# frozen_string_literal: true

module Workboard
  class AssignJobService < BaseService
    def initialize(job:, employee_id:, assigned_by:)
      @job = job
      @employee_id = employee_id
      @assigned_by = assigned_by
    end

    def call
      employee = Employee.find(@employee_id)

      @job.assigned_to = employee
      @job.assigned_by = @assigned_by.employee if @assigned_by.employee
      @job.assigned_at = Time.current

      if @job.save
        success(data: { job: @job, employee: employee }, message: "Job assigned successfully")
      else
        failure(error: @job.errors.full_messages.join(", "), data: { job: @job })
      end
    rescue ActiveRecord::RecordNotFound
      failure(error: "Employee not found", data: { job: @job })
    rescue StandardError => e
      failure(error: "Failed to assign job: #{e.message}", data: { job: @job })
    end
  end
end
