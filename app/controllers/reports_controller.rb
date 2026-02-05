# frozen_string_literal: true

class ReportsController < ApplicationController
  before_action :set_report, only: [ :show, :edit, :update, :destroy, :generate ]

  def index
    @reports = Report.includes(:created_by).ordered
  end

  def show
    # Show saved report details
  end

  def new
    @report = Report.new
  end

  def create
    result = Reporting::CreateReportService.call(
      report_params: report_params,
      created_by: current_user
    )

    if result.success?
      redirect_to report_path(result.data[:report]), notice: "Report created successfully."
    else
      @report = result.data[:report]
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @report
  end

  def update
    authorize @report

    result = Reporting::UpdateReportService.call(
      report: @report,
      report_params: report_params,
      updated_by: current_user
    )

    if result.success?
      redirect_to report_path(@report), notice: "Report updated successfully."
    else
      flash.now[:alert] = result.error
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @report

    if @report.soft_delete
      redirect_to reports_path, notice: "Report deleted successfully."
    else
      redirect_to reports_path, alert: "Failed to delete report."
    end
  end

  # Report generation actions
  def labor
    # Labor report page
    @start_date = params[:start_date]&.to_date || Date.current.beginning_of_week
    @end_date = params[:end_date]&.to_date || Date.current.end_of_week

    if params[:generate]
      result = Reporting::GenerateLaborReportService.call(
        start_date: @start_date,
        end_date: @end_date,
        employee_ids: params[:employee_ids]
      )

      if result.success?
        @report_data = result.data
      else
        flash.now[:alert] = result.error
      end
    end
  end

  def equipment_utilization
    # Equipment utilization report page
    @start_date = params[:start_date]&.to_date || Date.current.beginning_of_month
    @end_date = params[:end_date]&.to_date || Date.current.end_of_month

    if params[:generate]
      result = Reporting::GenerateEquipmentUtilizationReportService.call(
        start_date: @start_date,
        end_date: @end_date,
        equipment_ids: params[:equipment_ids]
      )

      if result.success?
        @report_data = result.data
      else
        flash.now[:alert] = result.error
      end
    end
  end

  def safety_compliance
    # Safety compliance report page
    @start_date = params[:start_date]&.to_date || Date.current.beginning_of_month
    @end_date = params[:end_date]&.to_date || Date.current.end_of_month

    if params[:generate]
      result = Reporting::GenerateSafetyComplianceReportService.call(
        start_date: @start_date,
        end_date: @end_date
      )

      if result.success?
        @report_data = result.data
      else
        flash.now[:alert] = result.error
      end
    end
  end

  private

  def set_report
    @report = Report.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to reports_path, alert: "Report not found."
  end

  def report_params
    params.require(:report).permit(
      :name,
      :report_type,
      :description,
      :config_json,
      :is_scheduled,
      :schedule_frequency,
      :email_recipients
    )
  end
end
