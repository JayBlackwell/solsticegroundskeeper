# frozen_string_literal: true

module Workboard
  class UpdateJobService < BaseService
    def initialize(job:, job_params:, updated_by:)
      @job = job
      @job_params = job_params
      @updated_by = updated_by
    end

    def call
      # Extract equipment_ids before updating
      equipment_ids = @job_params.delete(:equipment_ids)

      if @job.update(@job_params)
        # Update equipment associations if provided
        update_equipment_associations(equipment_ids) if equipment_ids

        success(data: { job: @job }, message: "Job updated successfully")
      else
        failure(error: @job.errors.full_messages.join(", "), data: { job: @job })
      end
    rescue StandardError => e
      failure(error: "Failed to update job: #{e.message}", data: { job: @job })
    end

    private

    def update_equipment_associations(equipment_ids)
      # Remove existing associations
      @job.job_equipment.destroy_all

      # Create new associations
      equipment_ids.reject(&:blank?).each do |equipment_id|
        JobEquipment.create!(
          job: @job,
          equipment_id: equipment_id,
          assigned_at: Time.current
        )
      end
    end
  end
end
