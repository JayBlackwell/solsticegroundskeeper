# frozen_string_literal: true

module TurfManagement
  class PinLocationsController < ApplicationController
    before_action :set_pin_location, only: [ :show, :edit, :update, :destroy ]

    def index
      @pin_locations = PinLocation.ordered
    end

    def show
    end

    def new
      @pin_location = PinLocation.new
    end

    def edit
    end

    def create
      @pin_location = PinLocation.new(pin_location_params)

      if @pin_location.save
        redirect_to turf_management_pin_locations_path, notice: "Pin location created successfully."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def update
      if @pin_location.update(pin_location_params)
        redirect_to turf_management_pin_locations_path, notice: "Pin location updated successfully."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @pin_location.update(deleted_at: Time.current)
      redirect_to turf_management_pin_locations_path, notice: "Pin location deleted successfully."
    end

    private

    def set_pin_location
      @pin_location = PinLocation.unscoped.find(params[:id])
    end

    def pin_location_params
      params.require(:pin_location).permit(:name)
    end
  end
end
