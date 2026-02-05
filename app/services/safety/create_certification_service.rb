# frozen_string_literal: true

module Safety
  class CreateCertificationService < BaseService
    def initialize(certification_params:, created_by:)
      @certification_params = certification_params
      @created_by = created_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      create_certification
      success(data: { certification: @certification })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message)
    rescue StandardError => e
      failure(error: "Failed to create certification: #{e.message}")
    end

    private

    def validate_inputs
      if @certification_params.blank?
        @error = "Certification parameters are required"
        return
      end

      if @created_by.blank?
        @error = "Creator is required"
        return
      end

      unless @created_by.is_a?(User)
        @error = "Creator must be a User"
      end
    end

    def create_certification
      @certification = Certification.new(@certification_params)
      @certification.save!
    end
  end
end
