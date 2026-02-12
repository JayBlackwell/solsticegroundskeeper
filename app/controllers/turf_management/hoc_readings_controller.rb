# frozen_string_literal: true

module TurfManagement
  class HocReadingsController < ApplicationController
    before_action :set_hoc_area, only: [ :create ]

    def index
      @selected_date = params[:date]&.to_date || Date.current
      @hoc_areas = HocArea.active.ordered

      # Get readings for selected date
      @readings_by_area = {}
      @hoc_areas.each do |area|
        @readings_by_area[area.id] = area.reading_for_date(@selected_date)
      end
    end

    def daily
      @selected_date = params[:date]&.to_date || Date.current
      @hoc_areas = HocArea.active.ordered

      # Get readings for selected date
      @readings_by_area = {}
      @hoc_areas.each do |area|
        @readings_by_area[area.id] = area.reading_for_date(@selected_date)
      end
    end

    def create
      @reading = @hoc_area.hoc_readings.new(hoc_reading_params)

      if @reading.save
        redirect_to daily_turf_management_hoc_readings_path(date: @reading.reading_date),
                    notice: "Reading recorded successfully."
      else
        redirect_to daily_turf_management_hoc_readings_path,
                    alert: @reading.errors.full_messages.join(", ")
      end
    end

    def bulk_create
      @selected_date = params[:date]&.to_date || Date.current
      readings_params = params[:readings] || {}

      success_count = 0
      errors = []

      readings_params.each do |area_id, reading_data|
        next if reading_data[:measurement].blank?

        hoc_area = HocArea.find(area_id)
        existing_reading = hoc_area.reading_for_date(@selected_date)

        if existing_reading
          # Update existing reading
          if existing_reading.update(measurement: reading_data[:measurement], notes: reading_data[:notes])
            success_count += 1
          else
            errors << "#{hoc_area.name}: #{existing_reading.errors.full_messages.join(', ')}"
          end
        else
          # Create new reading
          reading = hoc_area.hoc_readings.new(
            reading_date: @selected_date,
            measurement: reading_data[:measurement],
            notes: reading_data[:notes]
          )

          if reading.save
            success_count += 1
          else
            errors << "#{hoc_area.name}: #{reading.errors.full_messages.join(', ')}"
          end
        end
      end

      if errors.any?
        redirect_to daily_turf_management_hoc_readings_path(date: @selected_date),
                    alert: "Some readings failed: #{errors.join('; ')}"
      else
        redirect_to daily_turf_management_hoc_readings_path(date: @selected_date),
                    notice: "#{success_count} reading(s) recorded successfully."
      end
    end

    def destroy
      reading = HocReading.unscoped.find(params[:id])
      reading.update(deleted_at: Time.current)

      redirect_to daily_turf_management_hoc_readings_path(date: reading.reading_date),
                  notice: "Reading deleted successfully."
    end

    private

    def set_hoc_area
      @hoc_area = HocArea.find(params[:hoc_area_id])
    end

    def hoc_reading_params
      params.require(:hoc_reading).permit(:reading_date, :measurement, :notes)
    end
  end
end
