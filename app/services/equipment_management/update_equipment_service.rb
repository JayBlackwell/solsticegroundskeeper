# frozen_string_literal: true

module EquipmentManagement
  class UpdateEquipmentService < BaseService
    def initialize(equipment:, equipment_params:, updated_by:)
      @equipment = equipment
      @equipment_params = equipment_params
      @updated_by = updated_by
    end

    def call
      # Don't allow updating deleted equipment
      if @equipment.deleted_at.present?
        return failure(
          error: "Cannot update deleted equipment",
          data: { equipment: @equipment }
        )
      end

      if @equipment.update(@equipment_params)
        success(
          data: { equipment: @equipment },
          message: "Equipment updated successfully"
        )
      else
        failure(
          error: @equipment.errors.full_messages.join(", "),
          data: { equipment: @equipment }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to update equipment: #{e.message}",
        data: { equipment: @equipment }
      )
    end
  end
end
