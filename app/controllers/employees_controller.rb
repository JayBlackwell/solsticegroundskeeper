# frozen_string_literal: true

class EmployeesController < ApplicationController
  before_action :set_employee, only: [ :show, :edit, :update, :destroy, :clock_in, :clock_out ]

  def index
    @pagy, @employees = pagy(
      Employee.includes(:department, :team, :current_job)
              .order(:last_name, :first_name),
      items: 20
    )

    @employees_by_status = {
      active: Employee.active.count,
      inactive: Employee.inactive.count,
      clocked_in: Employee.clocked_in.count,
      total: Employee.count
    }
  end

  def show
    @time_entries = @employee.time_entries.includes(:job).order(created_at: :desc).limit(10)
    @recent_jobs = @employee.jobs.includes(:task).order(created_at: :desc).limit(5)
  end

  def new
    @employee = Employee.new
    load_form_data
  end

  def create
    result = Employees::CreateEmployeeService.call(
      employee_params: employee_params,
      created_by: current_user
    )

    if result.success?
      redirect_to employee_path(result.data[:employee]), notice: "Employee created successfully."
    else
      @employee = result.data[:employee]
      load_form_data
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @employee
    load_form_data
  end

  def update
    authorize @employee

    result = Employees::UpdateEmployeeService.call(
      employee: @employee,
      employee_params: employee_params,
      updated_by: current_user
    )

    if result.success?
      redirect_to employee_path(@employee), notice: "Employee updated successfully."
    else
      load_form_data
      flash.now[:alert] = result.error
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @employee

    if @employee.soft_delete
      redirect_to employees_path, notice: "Employee deactivated successfully."
    else
      redirect_to employees_path, alert: "Failed to deactivate employee."
    end
  end

  def clock_in
    authorize @employee

    result = Employees::ClockInService.call(
      employee: @employee,
      job_id: params[:job_id]
    )

    if result.success?
      redirect_to employee_path(@employee), notice: "Clocked in successfully."
    else
      redirect_to employee_path(@employee), alert: result.error
    end
  end

  def clock_out
    authorize @employee

    result = Employees::ClockOutService.call(
      employee: @employee
    )

    if result.success?
      redirect_to employee_path(@employee), notice: "Clocked out successfully."
    else
      redirect_to employee_path(@employee), alert: result.error
    end
  end

  private

  def set_employee
    @employee = Employee.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to employees_path, alert: "Employee not found."
  end

  def load_form_data
    @departments = Department.order(:name)
    @teams = Team.order(:name)
  end

  def employee_params
    params.require(:employee).permit(
      :employee_number,
      :first_name,
      :last_name,
      :email,
      :phone,
      :hire_date,
      :birth_date,
      :role,
      :status,
      :department_id,
      :team_id,
      :hourly_rate,
      :salary,
      :kiosk_pin,
      :kiosk_access,
      :mobile_app_access,
      :show_on_display_board,
      :address,
      :city,
      :state,
      :zip_code,
      :emergency_contact_name,
      :emergency_contact_phone,
      :notes
    )
  end
end
