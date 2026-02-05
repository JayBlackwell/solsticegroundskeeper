# frozen_string_literal: true

module Employees
  class CreateEmployeeService < BaseService
    def initialize(employee_params:, created_by:)
      @employee_params = employee_params
      @created_by = created_by
    end

    def call
      employee = Employee.new(@employee_params)

      # Set defaults
      employee.status = :active if employee.status.blank?

      # Generate employee number if not provided
      if employee.employee_number.blank?
        employee.employee_number = generate_employee_number
      end

      if employee.save
        success(
          data: { employee: employee },
          message: "Employee created successfully"
        )
      else
        failure(
          error: employee.errors.full_messages.join(", "),
          data: { employee: employee }
        )
      end
    rescue StandardError => e
      failure(
        error: "Failed to create employee: #{e.message}",
        data: { employee: employee }
      )
    end

    private

    def generate_employee_number
      # Generate a unique employee number in format: EMP-YYYY-####
      year = Time.current.year
      last_employee = Employee.where("employee_number LIKE ?", "EMP-#{year}-%")
                             .order(employee_number: :desc)
                             .first

      if last_employee && last_employee.employee_number =~ /EMP-#{year}-(\d+)/
        sequence = Regexp.last_match(1).to_i + 1
      else
        sequence = 1
      end

      format("EMP-%d-%04d", year, sequence)
    end
  end
end
