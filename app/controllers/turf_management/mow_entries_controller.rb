# frozen_string_literal: true

module TurfManagement
  class MowEntriesController < ApplicationController
    def index
      @selected_date = params[:date]&.to_date || Date.current
      @mow_entries = MowEntry.for_date(@selected_date).includes(:mow_pattern).ordered
    end

    def daily
      @selected_date = params[:date]&.to_date || Date.current
      @mow_patterns = MowPattern.active.ordered

      @entries_by_pattern = {}
      @mow_patterns.each do |pattern|
        @entries_by_pattern[pattern.id] = pattern.entry_for_date(@selected_date)
      end
    end

    def bulk_create
      @selected_date = params[:date]&.to_date || Date.current
      entries_params = params[:entries] || {}

      success_count = 0
      errors = []

      entries_params.each do |pattern_id, entry_data|
        next if entry_data[:direction].blank?

        mow_pattern = MowPattern.find(pattern_id)
        existing_entry = mow_pattern.entry_for_date(@selected_date)

        if existing_entry
          # Update existing entry
          if existing_entry.update(direction: entry_data[:direction], notes: entry_data[:notes])
            success_count += 1
          else
            errors << "#{mow_pattern.name}: #{existing_entry.errors.full_messages.join(', ')}"
          end
        else
          # Create new entry
          entry = mow_pattern.mow_entries.new(
            mow_date: @selected_date,
            direction: entry_data[:direction],
            notes: entry_data[:notes]
          )

          if entry.save
            success_count += 1
          else
            errors << "#{mow_pattern.name}: #{entry.errors.full_messages.join(', ')}"
          end
        end
      end

      if errors.any?
        redirect_to daily_turf_management_mow_entries_path(date: @selected_date),
                    alert: "#{success_count} entry/entries recorded. Errors: #{errors.join('; ')}"
      else
        redirect_to daily_turf_management_mow_entries_path(date: @selected_date),
                    notice: "#{success_count} mow entry/entries recorded successfully."
      end
    end

    def destroy
      @mow_entry = MowEntry.find(params[:id])
      @mow_entry.update(deleted_at: Time.current)
      redirect_back fallback_location: turf_management_mow_entries_path, notice: "Mow entry deleted."
    end
  end
end
