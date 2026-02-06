# frozen_string_literal: true

module Reporting
  class GenerateSafetyComplianceReportService < BaseService
    def initialize(start_date:, end_date:)
      @start_date = start_date
      @end_date = end_date
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      generate_report
      success(data: @report_data)
    rescue StandardError => e
      failure(error: "Failed to generate safety compliance report: #{e.message}")
    end

    private

    def validate_inputs
      if @start_date.blank? || @end_date.blank?
        @error = "Start date and end date are required"
        return
      end

      if @start_date > @end_date
        @error = "Start date must be before end date"
      end
    end

    def generate_report
      @report_data = {
        start_date: @start_date,
        end_date: @end_date,
        safety_cards: safety_cards_data,
        certifications: certifications_data,
        employee_compliance: employee_compliance_data,
        summary: {
          total_safety_cards: total_safety_cards,
          completed_safety_cards: completed_safety_cards,
          signature_compliance_rate: signature_compliance_rate,
          certifications_expiring: certifications_expiring_soon,
          employees_missing_certifications: employees_missing_certifications
        }
      }
    end

    def safety_cards_data
      SafetyCard.where(card_date: @start_date..@end_date)
                .includes(:safety_card_signatures, :created_by)
                .order(card_date: :desc)
    end

    def certifications_data
      Certification.includes(:employees)
                   .where(is_active: true)
                   .map do |cert|
        {
          certification: cert,
          total_employees: cert.employees.count,
          expiring_count: cert.employee_certifications.expiring_soon.count,
          expired_count: cert.employee_certifications.expired.count
        }
      end
    end

    def employee_compliance_data
      Employee.active.includes(:certifications).map do |employee|
        {
          employee: employee,
          total_certifications: employee.certifications.count,
          expired_certifications: employee.employee_certifications.expired.count,
          expiring_certifications: employee.employee_certifications.expiring_soon.count,
          safety_cards_signed: safety_cards_signed_by_employee(employee)
        }
      end.sort_by { |data| -data[:expired_certifications] }
    end

    def total_safety_cards
      SafetyCard.where(card_date: @start_date..@end_date).count
    end

    def completed_safety_cards
      SafetyCard.where(card_date: @start_date..@end_date).completed.count
    end

    def signature_compliance_rate
      total = total_safety_cards
      return 100.0 if total.zero?

      signed = safety_cards_data.count { |card| card.safety_card_signatures.any? }
      ((signed.to_f / total) * 100).round(2)
    end

    def certifications_expiring_soon
      EmployeeCertification.expiring_soon.count
    end

    def employees_missing_certifications
      # TODO: Add is_required column to certifications table to enable this metric
      # For now, return 0 since is_required column doesn't exist
      # required_cert_ids = Certification.where(is_required: true).pluck(:id)
      # return 0 if required_cert_ids.empty?
      #
      # Employee.active.count { |emp|
      #   emp_cert_ids = emp.employee_certifications.active.pluck(:certification_id)
      #   (required_cert_ids - emp_cert_ids).any?
      # }
      0
    end

    def safety_cards_signed_by_employee(employee)
      SafetyCardSignature.where(employee: employee)
                         .where(signed_at: @start_date..@end_date)
                         .count
    end
  end
end
