# frozen_string_literal: true

module Safety
  class UpdateSafetyCardService < BaseService
    def initialize(safety_card:, safety_card_params:, updated_by:)
      @safety_card = safety_card
      @safety_card_params = safety_card_params
      @updated_by = updated_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error, data: { safety_card: @safety_card }) if @error

      update_safety_card
      success(data: { safety_card: @safety_card })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message, data: { safety_card: @safety_card })
    rescue StandardError => e
      failure(error: "Failed to update safety card: #{e.message}", data: { safety_card: @safety_card })
    end

    private

    def validate_inputs
      if @safety_card.blank?
        @error = "Safety card is required"
        return
      end

      if @safety_card_params.blank?
        @error = "Safety card parameters are required"
        return
      end

      if @updated_by.blank?
        @error = "Updater is required"
        return
      end

      # Can only edit draft cards
      if @safety_card.active? || @safety_card.completed?
        @error = "Cannot edit an active or completed safety card"
        return
      end

      unless @updated_by.is_a?(User)
        @error = "Updater must be a User"
      end
    end

    def update_safety_card
      @safety_card.assign_attributes(@safety_card_params)

      # Remove blank items
      @safety_card.safety_card_items.each do |item|
        item.mark_for_destruction if item.item_text.blank? && !item.marked_for_destruction?
      end

      @safety_card.save!
    end
  end
end
