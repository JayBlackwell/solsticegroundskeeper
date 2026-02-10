# frozen_string_literal: true

module Workboard
  class JobsController < ApplicationController
    before_action :set_job, only: [ :show, :edit, :update, :destroy, :assign, :start, :complete ]

    def index
      # Date filtering - default to today
      @selected_date = params[:date]&.to_date || Date.current

      # Build query for selected date
      jobs_query = Job.includes(:task, :assigned_to, :assigned_by, :equipment_items)
                      .where(deleted_at: nil)
                      .where("job_date = ? OR (job_date <= ? AND end_date >= ?)",
                             @selected_date, @selected_date, @selected_date)

      # Order by priority (high to low), then by sequence_order, then by created_at
      all_jobs = jobs_query.order(priority: :desc, sequence_order: :asc, created_at: :asc)

      # Get all priority levels that have jobs for this date
      priorities_with_jobs = all_jobs.pluck(:priority).uniq.sort.reverse

      # Determine max priority to display
      # Can be expanded by user via max_priority param, or defaults based on existing jobs
      max_priority_param = params[:max_priority]&.to_i
      max_priority_from_jobs = priorities_with_jobs.max.to_i
      default_max = [ max_priority_from_jobs, 3 ].max # At least 3 priorities

      @max_priority = [ max_priority_param || default_max, 10 ].min # Cap at 10

      # Build complete priority list from 1 up to max (1, 2, 3...)
      # Lower priority numbers appear first (top of page)
      all_priorities = (1..@max_priority).to_a

      # Group jobs by priority dynamically
      @jobs_by_priority = {}
      all_priorities.each do |priority|
        @jobs_by_priority[priority] = all_jobs.where(priority: priority).to_a
      end

      # Store priorities for the view
      @priorities = all_priorities

      # Get the next available priority for new task batch
      @next_priority = [ @max_priority + 1, 10 ].min

      # Calculate workday hours for selected date
      @workday_hours = all_jobs.sum { |job| job.assigned_to ? (job.end_date && job.end_date > job.job_date ? 8.0 : 8.0) : 0 }

      @jobs_by_status = {
        pending: jobs_query.pending.count,
        in_progress: jobs_query.in_progress.count,
        completed: jobs_query.completed.count,
        cancelled: jobs_query.where(status: "cancelled").count
      }
    end

    def show
      @time_entries = @job.time_entries.includes(:employee).order(created_at: :desc)
    end

    def new
      @job = Job.new(params[:job]&.permit(:job_date, :priority))
      @tasks = Task.active.ordered
      @employees = Employee.active.order(:last_name, :first_name)
    end

    def create
      result = Workboard::CreateJobService.call(
        job_params: job_params,
        created_by: current_user
      )

      if result.success?
        redirect_to workboard_job_path(result.data[:job]), notice: "Job created successfully."
      else
        @job = result.data[:job]
        @tasks = Task.active.ordered
        @employees = Employee.active.order(:last_name, :first_name)
        flash.now[:alert] = result.error
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @tasks = Task.active.ordered
      @employees = Employee.active.order(:last_name, :first_name)
    end

    def update
      result = Workboard::UpdateJobService.call(
        job: @job,
        job_params: job_params,
        updated_by: current_user
      )

      if result.success?
        redirect_to workboard_job_path(@job), notice: "Job updated successfully."
      else
        @tasks = Task.active.ordered
        @employees = Employee.active.order(:last_name, :first_name)
        flash.now[:alert] = result.error
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @job.soft_delete
        redirect_to workboard_jobs_path, notice: "Job deleted successfully."
      else
        redirect_to workboard_jobs_path, alert: "Failed to delete job."
      end
    end

    def assign
      if request.get?
        # Show assignment form
        @employees = Employee.active.order(:last_name, :first_name)
        render :assign
      else
        # Process assignment
        result = Workboard::AssignJobService.call(
          job: @job,
          employee_id: params[:employee_id],
          assigned_by: current_user
        )

        if result.success?
          redirect_to workboard_job_path(@job), notice: "Job assigned successfully."
        else
          @employees = Employee.active.order(:last_name, :first_name)
          flash.now[:alert] = result.error
          render :assign, status: :unprocessable_entity
        end
      end
    end

    def start
      result = Workboard::StartJobService.call(
        job: @job,
        employee: current_user.employee
      )

      if result.success?
        redirect_to workboard_job_path(@job), notice: "Job started."
      else
        redirect_to workboard_job_path(@job), alert: result.error
      end
    end

    def complete
      result = Workboard::CompleteJobService.call(
        job: @job,
        employee: current_user.employee,
        completion_notes: params[:completion_notes]
      )

      if result.success?
        redirect_to workboard_jobs_path, notice: "Job completed successfully."
      else
        redirect_to workboard_job_path(@job), alert: result.error
      end
    end

    def reorder
      job_ids = params[:job_ids] || []
      priority = params[:priority]&.to_i

      job_ids.each_with_index do |job_id, index|
        job = Job.find_by(id: job_id)
        next unless job

        # Only update if the job is in the correct priority group
        if job.priority == priority
          job.update_column(:sequence_order, index)
        end
      end

      head :ok
    rescue StandardError => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    def delete_batch
      date = params[:date]&.to_date || Date.current
      priority = params[:priority]&.to_i
      max_priority = params[:max_priority]&.to_i || 3

      return head :bad_request unless priority

      # Find all jobs in this batch for this date
      jobs = Job.where(deleted_at: nil)
                .where("job_date = ? OR (job_date <= ? AND end_date >= ?)", date, date, date)
                .where(priority: priority)

      if jobs.any?
        redirect_to workboard_jobs_path(date: date, max_priority: max_priority),
                    alert: "Cannot delete batch with jobs. Please delete or move jobs first."
      else
        # When deleting an empty batch, we need to shift priorities to close the gap
        Job.transaction do
          # Shift all higher priorities down by 1 to close the gap
          ((priority + 1)..max_priority).each do |p|
            Job.where(deleted_at: nil)
               .where("job_date = ? OR (job_date <= ? AND end_date >= ?)", date, date, date)
               .where(priority: p)
               .update_all(priority: p - 1)
          end
        end

        # After shifting, reduce max_priority by 1
        new_max_priority = max_priority - 1

        redirect_to workboard_jobs_path(date: date, max_priority: new_max_priority),
                    notice: "Task batch removed."
      end
    rescue StandardError => e
      redirect_to workboard_jobs_path(date: date), alert: e.message
    end

    def reorder_batches
      date = params[:date]&.to_date || Date.current
      priorities = params[:priorities] || []

      # priorities is an array like [1, 3, 2] representing new order (low to high)
      # Index 0 = priority 1 (top), Index 1 = priority 2, etc.
      # We need to reassign job priorities based on this new order

      return head :bad_request if priorities.empty?

      Job.transaction do
        # Step 1: Move all batches to temporary negative priorities to avoid conflicts
        priorities.each_with_index do |old_priority, index|
          old_priority = old_priority.to_i
          temp_priority = -(index + 1) # Use negative numbers as temp values

          # Find all jobs in this batch for this date
          jobs = Job.where(deleted_at: nil)
                    .where("job_date = ? OR (job_date <= ? AND end_date >= ?)", date, date, date)
                    .where(priority: old_priority)

          # Update to temporary priority
          jobs.update_all(priority: temp_priority) if jobs.any?
        end

        # Step 2: Move from temporary to final priorities
        priorities.each_with_index do |_old_priority, index|
          temp_priority = -(index + 1)
          new_priority = index + 1 # First batch = priority 1, second = priority 2, etc.

          # Find jobs with the temporary priority
          jobs = Job.where(deleted_at: nil)
                    .where("job_date = ? OR (job_date <= ? AND end_date >= ?)", date, date, date)
                    .where(priority: temp_priority)

          # Update to final priority
          jobs.update_all(priority: new_priority) if jobs.any?
        end
      end

      head :ok
    rescue StandardError => e
      render json: { error: e.message }, status: :unprocessable_entity
    end

    private

    def set_job
      @job = Job.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      redirect_to workboard_jobs_path, alert: "Job not found."
    end

    def job_params
      params.require(:job).permit(
        :task_id,
        :employee_id,
        :job_date,
        :end_date,
        :priority,
        :special_instructions,
        :notes,
        equipment_item_ids: []
      )
    end
  end
end
