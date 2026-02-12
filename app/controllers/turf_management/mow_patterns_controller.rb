# frozen_string_literal: true

module TurfManagement
  class MowPatternsController < ApplicationController
    before_action :set_mow_pattern, only: [ :show, :edit, :update, :destroy ]

    def index
      @mow_patterns = MowPattern.ordered
      @active_patterns = @mow_patterns.active
      @inactive_patterns = @mow_patterns.where(is_active: false)
    end

    def show
    end

    def new
      @mow_pattern = MowPattern.new
    end

    def edit
    end

    def create
      @mow_pattern = MowPattern.new(mow_pattern_params)

      if @mow_pattern.save
        redirect_to turf_management_mow_patterns_path, notice: "Mow pattern created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @mow_pattern.update(mow_pattern_params)
        redirect_to turf_management_mow_patterns_path, notice: "Mow pattern updated successfully."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @mow_pattern.update(deleted_at: Time.current)
      redirect_to turf_management_mow_patterns_path, notice: "Mow pattern deleted successfully."
    end

    private

    def set_mow_pattern
      @mow_pattern = MowPattern.unscoped.find(params[:id])
    end

    def mow_pattern_params
      params.require(:mow_pattern).permit(:name, :description, :area_type, :is_active, :sort_order)
    end
  end
end
