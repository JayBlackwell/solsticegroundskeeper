# frozen_string_literal: true

module Safety
  class SignSafetyCardService < BaseService
    def initialize(safety_card:, employee:)
      @safety_card = safety_card
      @employee = employee
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      create_signature
      update_card_if_complete

      success(data: { signature: @signature, safety_card: @safety_card })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message)
    rescue StandardError => e
      failure(error: "Failed to sign safety card: #{e.message}")
    end

    private

    def validate_inputs
      if @safety_card.blank?
        @error = "Safety card is required"
        return
      end

      if @employee.blank?
        @error = "Employee is required"
        return
      end

      unless @safety_card.active?
        @error = "Can only sign active safety cards"
        return
      end

      if @safety_card.signed_by?(@employee)
        @error = "You have already signed this safety card"
      end
    end

    def create_signature
      @signature = @safety_card.safety_card_signatures.create!(
        employee: @employee,
        signed_at: Time.current
      )
    end

    def update_card_if_complete
      # If all required employees have signed, mark as completed
      # For now, we'll keep it simple and not auto-complete
      # This logic can be enhanced based on business rules
    end
  end
end
