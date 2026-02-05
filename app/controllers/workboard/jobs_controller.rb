# frozen_string_literal: true

module Workboard
  class JobsController < ApplicationController
    before_action :set_job, only: [ :show, :edit, :update, :destroy, :assign, :start, :complete ]

    def index
      @pagy, @jobs = pagy(
        Job.includes(:task, :assigned_to, :assigned_by, :equipment_items)
           .where(deleted_at: nil)
           .order(created_at: :desc),
        items: 20
      )

      @jobs_by_status = {
        pending: Job.pending.count,
        in_progress: Job.in_progress.count,
        completed: Job.completed.count,
        cancelled: Job.where(status: "cancelled").count
      }
    end

    def show
      @time_entries = @job.time_entries.includes(:employee).order(created_at: :desc)
    end

    def new
      @job = Job.new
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
      result = Workboard::AssignJobService.call(
        job: @job,
        employee_id: params[:employee_id],
        assigned_by: current_user
      )

      if result.success?
        redirect_to workboard_job_path(@job), notice: "Job assigned successfully."
      else
        redirect_to workboard_job_path(@job), alert: result.error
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

    private

    def set_job
      @job = Job.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      redirect_to workboard_jobs_path, alert: "Job not found."
    end

    def job_params
      params.require(:job).permit(
        :task_id,
        :assigned_to_id,
        :scheduled_date,
        :due_date,
        :priority,
        :description,
        :notes,
        :location,
        equipment_item_ids: []
      )
    end
  end
end
