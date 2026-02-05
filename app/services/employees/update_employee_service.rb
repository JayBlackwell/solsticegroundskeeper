# frozen_string_literal: true

module Employees
  class UpdateEmployeeService < BaseService
    def initialize(employee:, employee_params:, updated_by:)
      @employee = employee
      @employee_params = employee_params
      @updated_by = updated_by
    end

    def call
      # Don't allow updating deleted employees
      if @employee.deleted_at.present?
        return failure(
          error: "Cannot update terminated employee",
          data: { employee: @employee }
        )
      end

      if @employee.update(@employee_params)
        success(
          data: { employee: @employee },
          message: "Employee updated successfully"
        )
      else
        failure(
          error: @employee.errors.full_messages.join(", "),
          data: { employee: @employee }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to update employee: #{e.message}",
        data: { employee: @employee }
      )
    end
  end
end
