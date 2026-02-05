# frozen_string_literal: true

module EquipmentManagement
  class CreateEquipmentService < BaseService
    def initialize(equipment_params:, created_by:)
      @equipment_params = equipment_params
      @created_by = created_by
    end

    def call
      equipment = Equipment.new(@equipment_params)

      # Set defaults
      equipment.status = :available if equipment.status.blank?
      equipment.is_active = true if equipment.is_active.nil?
      equipment.current_hours ||= 0
      equipment.starting_hours ||= 0
      equipment.sort_order ||= Equipment.maximum(:sort_order).to_i + 10

      # Generate equipment number if not provided
      if equipment.equipment_number.blank?
        equipment.equipment_number = generate_equipment_number
      end

      if equipment.save
        success(
          data: { equipment: equipment },
          message: "Equipment created successfully"
        )
      else
        failure(
          error: equipment.errors.full_messages.join(", "),
          data: { equipment: equipment }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to create equipment: #{e.message}",
        data: { equipment: equipment }
      )
    end

    private

    def generate_equipment_number
      # Generate a unique equipment number in format: EQ-YYYY-####
      year = Time.current.year
      last_equipment = Equipment.where("equipment_number LIKE ?", "EQ-#{year}-%")
                                .order(equipment_number: :desc)
                                .first

      if last_equipment && last_equipment.equipment_number =~ /EQ-#{year}-(\d+)/
        sequence = Regexp.last_match(1).to_i + 1
      else
        sequence = 1
      end

      format("EQ-%d-%04d", year, sequence)
    end
  end
end
