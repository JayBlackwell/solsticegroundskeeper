# frozen_string_literal: true

module DisplayBoard
  class DisplayController < ApplicationController
    skip_before_action :authenticate_user! # Public display - no login required
    layout "display_board"

    def index
      # Date filtering - default to today
      @selected_date = params[:date]&.to_date || Date.current

      # Build query for selected date
      jobs_query = Job.includes(:task, :assigned_to, :assigned_by, :equipment_items)
                      .where(deleted_at: nil)
                      .where("job_date = ? OR (job_date <= ? AND end_date >= ?)",
                             @selected_date, @selected_date, @selected_date)

      # Order by priority (high to low), then by sequence_order
      @all_jobs = jobs_query.order(priority: :desc, sequence_order: :asc, created_at: :asc)

      # Group jobs by priority for display
      @max_priority = @all_jobs.pluck(:priority).max || 3
      all_priorities = (1..@max_priority).to_a

      @jobs_by_priority = {}
      all_priorities.each do |priority|
        @jobs_by_priority[priority] = @all_jobs.where(priority: priority).to_a
      end

      @priorities = all_priorities

      # Get all active employees for "Employees without Jobs" section
      @all_employees = Employee.active.order(:last_name, :first_name)

      # Employees with jobs assigned for today
      @assigned_employee_ids = @all_jobs.where.not(employee_id: nil).pluck(:employee_id).uniq

      # Employees without jobs
      @unassigned_employees = @all_employees.where.not(id: @assigned_employee_ids)

      # Calculate total workday hours
      @total_hours = @all_jobs.sum do |job|
        job.assigned_to ? 8.0 : 0
      end

      # Load HOC data for display
      @hoc_areas = HocArea.active.ordered
      @hoc_readings = {}
      @hoc_areas.each do |area|
        @hoc_readings[area.id] = area.reading_for_date(@selected_date)
      end

      # Respond to both HTML and JSON for AJAX refreshes
      respond_to do |format|
        format.html
        format.json do
          render json: {
            jobs_by_priority: @jobs_by_priority,
            unassigned_employees: @unassigned_employees,
            total_hours: @total_hours,
            updated_at: Time.current
          }
        end
      end
    end
  end
end
