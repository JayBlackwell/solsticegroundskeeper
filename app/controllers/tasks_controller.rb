# frozen_string_literal: true

class TasksController < ApplicationController
  before_action :set_task, only: [ :show, :edit, :update, :destroy, :toggle_favorite, :toggle_active ]

  def index
    @tasks = Task.includes(:task_group).ordered

    # Filter by task group if provided
    @tasks = @tasks.by_group(params[:task_group_id]) if params[:task_group_id].present?

    # Filter by active status
    @tasks = @tasks.active if params[:active_only] == "true"

    # Filter by favorites
    @tasks = @tasks.favorites if params[:favorites_only] == "true"

    # Filter by seasonal
    @tasks = @tasks.in_season if params[:in_season_only] == "true"

    @task_groups = TaskGroup.order(:name)
  end

  def show
  end

  def new
    @task = Task.new(is_active: true, sort_order: Task.maximum(:sort_order).to_i + 10)
    @task_groups = TaskGroup.order(:name)
  end

  def create
    @task = Task.new(task_params)

    if @task.save
      redirect_to tasks_path, notice: "Task created successfully."
    else
      @task_groups = TaskGroup.order(:name)
      flash.now[:alert] = @task.errors.full_messages.join(", ")
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @task_groups = TaskGroup.order(:name)
  end

  def update
    if @task.update(task_params)
      redirect_to tasks_path, notice: "Task updated successfully."
    else
      @task_groups = TaskGroup.order(:name)
      flash.now[:alert] = @task.errors.full_messages.join(", ")
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @task.jobs.exists?
      redirect_to tasks_path, alert: "Cannot delete task that has associated jobs. Deactivate it instead."
    elsif @task.soft_delete
      redirect_to tasks_path, notice: "Task deleted successfully."
    else
      redirect_to tasks_path, alert: "Failed to delete task."
    end
  end

  def toggle_favorite
    @task.update(is_favorite: !@task.is_favorite)
    redirect_to tasks_path, notice: "Task #{@task.is_favorite ? 'added to' : 'removed from'} favorites."
  end

  def toggle_active
    @task.update(is_active: !@task.is_active)
    redirect_to tasks_path, notice: "Task #{@task.is_active ? 'activated' : 'deactivated'}."
  end

  private

  def set_task
    @task = Task.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to tasks_path, alert: "Task not found."
  end

  def task_params
    params.require(:task).permit(
      :name,
      :short_name,
      :description,
      :task_group_id,
      :subgroup,
      :estimated_hours,
      :is_recurring,
      :recurrence_pattern,
      :color,
      :sort_order,
      :is_favorite,
      :is_active,
      :is_seasonal,
      :season_start_month,
      :season_end_month
    )
  end
end
