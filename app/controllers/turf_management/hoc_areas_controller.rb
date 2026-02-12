# frozen_string_literal: true

module TurfManagement
  class HocAreasController < ApplicationController
    before_action :set_hoc_area, only: [ :show, :edit, :update, :destroy ]

    def index
      @hoc_areas = HocArea.ordered
      @active_areas = @hoc_areas.active
      @inactive_areas = @hoc_areas.where(is_active: false)
    end

    def show
      @recent_readings = @hoc_area.hoc_readings.ordered.limit(10)
    end

    def new
      @hoc_area = HocArea.new
    end

    def create
      @hoc_area = HocArea.new(hoc_area_params)

      if @hoc_area.save
        redirect_to turf_management_hoc_areas_path, notice: "HOC Area created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
    end

    def update
      if @hoc_area.update(hoc_area_params)
        redirect_to turf_management_hoc_areas_path, notice: "HOC Area updated successfully."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @hoc_area.update(deleted_at: Time.current)
      redirect_to turf_management_hoc_areas_path, notice: "HOC Area deleted successfully."
    end

    private

    def set_hoc_area
      @hoc_area = HocArea.unscoped.find(params[:id])
    end

    def hoc_area_params
      params.require(:hoc_area).permit(:name, :measurement_unit, :sort_order, :is_active)
    end
  end
end
