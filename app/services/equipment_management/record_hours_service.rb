# frozen_string_literal: true

module EquipmentManagement
  class RecordHoursService < BaseService
    def initialize(equipment:, hours:, recorded_by:)
      @equipment = equipment
      @hours = hours.to_f
      @recorded_by = recorded_by
    end

    def call
      return failure(error: "Employee not found") unless @recorded_by
      return failure(error: "Hours must be greater than or equal to current hours") if @hours < @equipment.current_hours

      hour_reading = EquipmentHourReading.new(
        equipment: @equipment,
        recorded_by: @recorded_by,
        hour_reading: @hours,
        reading_date: Date.current
      )

      if hour_reading.save && @equipment.update(current_hours: @hours)
        success(
          data: { equipment: @equipment, hour_reading: hour_reading },
          message: "Hour reading recorded successfully"
        )
      else
        errors = [ @equipment.errors.full_messages, hour_reading.errors.full_messages ].flatten.join(", ")
        failure(
          error: errors.presence || "Failed to record hours",
          data: { equipment: @equipment }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to record hours: #{e.message}",
        data: { equipment: @equipment }
      )
    end
  end
end
