# frozen_string_literal: true

module Reporting
  class CreateReportService < BaseService
    def initialize(report_params:, created_by:)
      @report_params = report_params
      @created_by = created_by
      super()
    end

    def call
      validate_inputs
      return failure(error: @error) if @error

      create_report
      success(data: { report: @report })
    rescue ActiveRecord::RecordInvalid => e
      failure(error: e.message)
    rescue StandardError => e
      failure(error: "Failed to create report: #{e.message}")
    end

    private

    def validate_inputs
      if @report_params.blank?
        @error = "Report parameters are required"
        return
      end

      if @created_by.blank?
        @error = "Creator is required"
        return
      end

      unless @created_by.is_a?(User)
        @error = "Creator must be a User"
      end
    end

    def create_report
      @report = Report.new(@report_params)
      @report.created_by = @created_by
      @report.is_active = true
      @report.save!
    end
  end
end
