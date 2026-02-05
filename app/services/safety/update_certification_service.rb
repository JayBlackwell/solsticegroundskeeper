# frozen_string_literal: true

module Safety
  class UpdateCertificationService < BaseService
    def initialize(certification:, certification_params:, updated_by:)
      @certification = certification
      @certification_params = certification_params
      @updated_by = updated_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      update_certification
      success(data: { certification: @certification })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message)
    rescue StandardError => e
      failure(error: "Failed to update certification: #{e.message}")
    end

    private

    def validate_inputs
      if @certification.blank?
        @error = "Certification is required"
        return
      end

      if @certification_params.blank?
        @error = "Certification parameters are required"
        return
      end

      if @updated_by.blank?
        @error = "Updater is required"
        return
      end

      unless @updated_by.is_a?(User)
        @error = "Updater must be a User"
      end
    end

    def update_certification
      @certification.assign_attributes(@certification_params)
      @certification.save!
    end
  end
end
