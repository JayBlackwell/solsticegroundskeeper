# frozen_string_literal: true

module Reporting
  class UpdateReportService < BaseService
    def initialize(report:, report_params:, updated_by:)
      @report = report
      @report_params = report_params
      @updated_by = updated_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      update_report
      success(data: { report: @report })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message)
    rescue StandardError => e
      failure(error: "Failed to update report: #{e.message}")
    end

    private

    def validate_inputs
      if @report.blank?
        @error = "Report is required"
        return
      end

      if @report_params.blank?
        @error = "Report parameters are required"
        return
      end

      if @updated_by.blank?
        @error = "Updater is required"
        return
      end

      unless @updated_by.is_a?(User)
        @error = "Updater must be a User"
      end
    end

    def update_report
      @report.assign_attributes(@report_params)
      @report.save!
    end
  end
end
