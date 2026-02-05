# frozen_string_literal: true

module EquipmentManagement
  class AddFuelService < BaseService
    def initialize(equipment:, gallons:, cost: nil, recorded_by:)
      @equipment = equipment
      @gallons = gallons.to_f
      @cost = cost&.to_f
      @recorded_by = recorded_by
    end

    def call
      return failure(error: "Employee not found") unless @recorded_by
      return failure(error: "Gallons must be greater than zero") if @gallons <= 0

      fuel_entry = FuelEntry.new(
        equipment: @equipment,
        recorded_by: @recorded_by,
        gallons: @gallons,
        cost: @cost,
        current_hours: @equipment.current_hours,
        recorded_at: Time.current
      )

      if fuel_entry.save
        success(
          data: { equipment: @equipment, fuel_entry: fuel_entry },
          message: "Fuel entry added successfully"
        )
      else
        failure(
          error: fuel_entry.errors.full_messages.join(", "),
          data: { equipment: @equipment }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to add fuel entry: #{e.message}",
        data: { equipment: @equipment }
      )
    end
  end
end
