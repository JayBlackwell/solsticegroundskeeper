# frozen_string_literal: true

class SafetyCardsController < ApplicationController
  before_action :set_safety_card, only: [ :show, :edit, :update, :destroy, :publish, :sign ]

  def index
    @pagy, @safety_cards = pagy(
      SafetyCard.includes(:created_by, :safety_card_items, :safety_card_signatures)
                .ordered,
      items: 20
    )

    @cards_by_status = {
      active: SafetyCard.active.count,
      draft: SafetyCard.draft.count,
      completed: SafetyCard.completed.count,
      total: SafetyCard.count
    }
  end

  def show
    @safety_card_items = @safety_card.safety_card_items.order(:sequence_order, :id)
    @signatures = @safety_card.safety_card_signatures.includes(:employee).order(created_at: :desc)
  end

  def new
    @safety_card = SafetyCard.new(card_date: Date.current)
    3.times { @safety_card.safety_card_items.build }
  end

  def create
    result = Safety::CreateSafetyCardService.call(
      safety_card_params: safety_card_params,
      created_by: current_user
    )

    if result.success?
      redirect_to safety_card_path(result.data[:safety_card]), notice: "Safety card created successfully."
    else
      @safety_card = result.data&.dig(:safety_card) || SafetyCard.new(safety_card_params)
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @safety_card
  end

  def update
    authorize @safety_card

    result = Safety::UpdateSafetyCardService.call(
      safety_card: @safety_card,
      safety_card_params: safety_card_params,
      updated_by: current_user
    )

    if result.success?
      redirect_to safety_card_path(@safety_card), notice: "Safety card updated successfully."
    else
      @safety_card = result.data&.dig(:safety_card) || @safety_card
      flash.now[:alert] = result.error
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @safety_card

    if @safety_card.soft_delete
      redirect_to safety_cards_path, notice: "Safety card deleted successfully."
    else
      redirect_to safety_cards_path, alert: "Failed to delete safety card."
    end
  end

  def publish
    authorize @safety_card

    if @safety_card.publish!
      redirect_to safety_card_path(@safety_card), notice: "Safety card published successfully."
    else
      redirect_to safety_card_path(@safety_card), alert: "Failed to publish safety card."
    end
  end

  def sign
    result = Safety::SignSafetyCardService.call(
      safety_card: @safety_card,
      employee: current_user.employee
    )

    if result.success?
      redirect_to safety_card_path(@safety_card), notice: "Safety card signed successfully."
    else
      redirect_to safety_card_path(@safety_card), alert: result.error
    end
  end

  private

  def set_safety_card
    @safety_card = SafetyCard.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to safety_cards_path, alert: "Safety card not found."
  end

  def safety_card_params
    params.require(:safety_card).permit(
      :title,
      :card_date,
      :description,
      :status,
      safety_card_items_attributes: [ :id, :item_text, :is_checked, :sequence_order, :_destroy ]
    )
  end
end
