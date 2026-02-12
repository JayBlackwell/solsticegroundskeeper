# frozen_string_literal: true

module TurfManagement
  class PinPlacementsController < ApplicationController
    def index
      @selected_date = params[:date]&.to_date || Date.current
      @pin_placements = PinPlacement.for_date(@selected_date).includes(:pin_location).ordered
    end

    def daily
      @selected_date = params[:date]&.to_date || Date.current
      @pin_locations = PinLocation.ordered

      # Build placements grid: 18 holes x N locations
      @placements_by_hole = {}
      (1..18).each do |hole|
        @placements_by_hole[hole] = {}
        @pin_locations.each do |location|
          placement = PinPlacement.find_by(
            pin_location: location,
            placement_date: @selected_date,
            hole_number: hole
          )
          @placements_by_hole[hole][location.id] = placement
        end
      end
    end

    def bulk_create
      @selected_date = params[:date]&.to_date || Date.current
      placements_params = params[:placements] || {}

      success_count = 0
      errors = []

      placements_params.each do |hole_number, location_data|
        location_data.each do |location_id, is_selected|
          next unless is_selected == "1"

          pin_location = PinLocation.find(location_id)

          # Check if placement already exists
          existing = PinPlacement.find_by(
            pin_location: pin_location,
            placement_date: @selected_date,
            hole_number: hole_number.to_i
          )

          if existing
            # Already exists, skip
            next
          else
            placement = PinPlacement.new(
              pin_location: pin_location,
              placement_date: @selected_date,
              hole_number: hole_number.to_i,
              notes: params.dig(:notes, hole_number)
            )

            if placement.save
              success_count += 1
            else
              errors << "Hole #{hole_number}: #{placement.errors.full_messages.join(', ')}"
            end
          end
        end
      end

      if errors.any?
        redirect_to daily_turf_management_pin_placements_path(date: @selected_date),
                    alert: "#{success_count} placement(s) recorded. Errors: #{errors.join('; ')}"
      else
        redirect_to daily_turf_management_pin_placements_path(date: @selected_date),
                    notice: "#{success_count} pin placement(s) recorded successfully."
      end
    end

    def destroy
      @pin_placement = PinPlacement.find(params[:id])
      @pin_placement.update(deleted_at: Time.current)
      redirect_back fallback_location: turf_management_pin_placements_path, notice: "Pin placement deleted."
    end
  end
end
