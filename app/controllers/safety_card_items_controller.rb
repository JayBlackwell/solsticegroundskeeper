# frozen_string_literal: true

class SafetyCardItemsController < ApplicationController
  before_action :set_safety_card
  before_action :set_safety_card_item

  def toggle_check
    # Only allow toggling if the safety card is active or completed (not draft)
    if @safety_card.draft?
      render json: { error: "Cannot check items on draft safety cards. Publish the card first." }, status: :unprocessable_entity
      return
    end

    # Toggle the check status
    if @safety_card_item.toggle_check!(current_user)
      render json: {
        success: true,
        is_checked: @safety_card_item.is_checked,
        checked_count: @safety_card.safety_card_items.checked.count,
        total_count: @safety_card.safety_card_items.count
      }
    else
      render json: { error: "Failed to toggle check" }, status: :unprocessable_entity
    end
  end

  private

  def set_safety_card
    @safety_card = SafetyCard.find(params[:safety_card_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Safety card not found" }, status: :not_found
  end

  def set_safety_card_item
    @safety_card_item = @safety_card.safety_card_items.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Safety card item not found" }, status: :not_found
  end
end
