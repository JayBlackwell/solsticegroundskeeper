# frozen_string_literal: true

module Workboard
  class CreateJobService < BaseService
    def initialize(job_params:, created_by:)
      @job_params = job_params
      @created_by = created_by
    end

    def call
      @job = Job.new(@job_params)
      @job.assigned_by = @created_by.employee if @created_by.employee
      @job.status = :pending

      if @job.save
        # Create job equipment associations if equipment_item_ids provided
        create_equipment_associations(@job) if @job_params[:equipment_item_ids].present?

        success(data: { job: @job }, message: "Job created successfully")
      else
        failure(error: @job.errors.full_messages.join(", "), data: { job: @job })
      end
    rescue StandardError => e
      failure(error: "Failed to create job: #{e.message}", data: { job: @job })
    end

    private

    def create_equipment_associations(job)
      equipment_ids = @job_params[:equipment_item_ids].reject(&:blank?)
      equipment_ids.each do |equipment_id|
        JobEquipment.create!(
          job: job,
          equipment_id: equipment_id,
          assigned_at: Time.current
        )
      end
    end
  end
end
