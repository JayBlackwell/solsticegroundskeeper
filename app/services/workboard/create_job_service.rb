# frozen_string_literal: true

module Workboard
  class CreateJobService < BaseService
    def initialize(job_params:, created_by:)
      @job_params = job_params
      @created_by = created_by
    end

    def call
      # Extract equipment_item_ids to handle separately
      equipment_ids = @job_params.delete(:equipment_item_ids)

      @job = Job.new(@job_params)
      @job.assigned_by_id = @created_by.id
      @job.status = :pending

      if @job.save
        # Create job equipment associations if equipment_item_ids provided
        create_equipment_associations(@job, equipment_ids) if equipment_ids.present?

        success(data: { job: @job }, message: "Job created successfully")
      else
        failure(error: @job.errors.full_messages.join(", "), data: { job: @job })
      end
    rescue StandardError => e
      failure(error: "Failed to create job: #{e.message}", data: { job: @job })
    end

    private

    def create_equipment_associations(job, equipment_ids)
      equipment_ids.reject(&:blank?).each do |equipment_id|
        JobEquipment.create!(
          job: job,
          equipment_id: equipment_id,
          assigned_at: Time.current
        )
      end
    end
  end
end
