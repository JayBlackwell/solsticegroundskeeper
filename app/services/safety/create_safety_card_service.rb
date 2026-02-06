# frozen_string_literal: true

module Safety
  class CreateSafetyCardService < BaseService
    def initialize(safety_card_params:, created_by:)
      @safety_card_params = safety_card_params
      @created_by = created_by
      super()
    end

    def call
      @safety_card = SafetyCard.new(@safety_card_params)

      validate_inputs
      return failure(error: @error, data: { safety_card: @safety_card }) if @error

      create_safety_card
      success(data: { safety_card: @safety_card })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message, data: { safety_card: @safety_card })
    rescue StandardError => e
      failure(error: "Failed to create safety card: #{e.message}", data: { safety_card: @safety_card })
    end

    private

    def validate_inputs
      if @safety_card_params.blank?
        @error = "Safety card parameters are required"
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

    def create_safety_card
      @safety_card.created_by = @created_by
      @safety_card.status ||= "draft"

      # Remove blank items before saving
      @safety_card.safety_card_items.each do |item|
        item.mark_for_destruction if item.item_text.blank?
      end

      @safety_card.save!
    end
  end
end
