# frozen_string_literal: true

class EquipmentController < ApplicationController
  before_action :set_equipment, only: [ :show, :edit, :update, :destroy, :record_hours, :add_fuel ]

  def index
    @pagy, @equipment_items = pagy(
      Equipment.includes(:equipment_category, :work_orders)
               .ordered,
      items: 20
    )

    @equipment_by_status = {
      available: Equipment.available.count,
      in_use: Equipment.in_use.count,
      maintenance: Equipment.maintenance.count,
      out_of_service: Equipment.out_of_service.count,
      total: Equipment.count
    }
  end

  def show
    @recent_work_orders = @equipment.work_orders.includes(:assigned_to).order(created_at: :desc).limit(5)
    @recent_hour_readings = @equipment.equipment_hour_readings.includes(:recorded_by).order(created_at: :desc).limit(10)
    @recent_fuel_entries = @equipment.fuel_entries.includes(:recorded_by).order(created_at: :desc).limit(10)
  end

  def new
    @equipment = Equipment.new
    load_form_data
  end

  def create
    result = EquipmentManagement::CreateEquipmentService.call(
      equipment_params: equipment_params,
      created_by: current_user
    )

    if result.success?
      redirect_to equipment_path(result.data[:equipment]), notice: "Equipment created successfully."
    else
      @equipment = result.data[:equipment]
      load_form_data
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @equipment
    load_form_data
  end

  def update
    authorize @equipment

    result = EquipmentManagement::UpdateEquipmentService.call(
      equipment: @equipment,
      equipment_params: equipment_params,
      updated_by: current_user
    )

    if result.success?
      redirect_to equipment_path(@equipment), notice: "Equipment updated successfully."
    else
      load_form_data
      flash.now[:alert] = result.error
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @equipment

    if @equipment.soft_delete
      redirect_to equipment_index_path, notice: "Equipment deactivated successfully."
    else
      redirect_to equipment_index_path, alert: "Failed to deactivate equipment."
    end
  end

  def record_hours
    authorize @equipment

    result = EquipmentManagement::RecordHoursService.call(
      equipment: @equipment,
      hours: params[:hours],
      recorded_by: current_user.employee
    )

    if result.success?
      redirect_to equipment_path(@equipment), notice: "Hour reading recorded successfully."
    else
      redirect_to equipment_path(@equipment), alert: result.error
    end
  end

  def add_fuel
    authorize @equipment

    result = EquipmentManagement::AddFuelService.call(
      equipment: @equipment,
      gallons: params[:gallons],
      cost: params[:cost],
      recorded_by: current_user.employee
    )

    if result.success?
      redirect_to equipment_path(@equipment), notice: "Fuel entry added successfully."
    else
      redirect_to equipment_path(@equipment), alert: result.error
    end
  end

  private

  def set_equipment
    @equipment = Equipment.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to equipment_index_path, alert: "Equipment not found."
  end

  def load_form_data
    @equipment_categories = EquipmentCategory.order(:name)
  end

  def equipment_params
    params.require(:equipment).permit(
      :name,
      :equipment_number,
      :nickname,
      :equipment_category_id,
      :manufacturer,
      :model,
      :serial_number,
      :year,
      :status,
      :is_active,
      :is_favorite,
      :show_on_display_board,
      :track_hours,
      :current_hours,
      :starting_hours,
      :service_interval_hours,
      :last_service_date,
      :next_service_due_date,
      :fuel_type,
      :fuel_capacity_gallons,
      :height_of_cut,
      :hoc_unit,
      :color,
      :sort_order,
      :maintenance_status,
      :notes,
      :photo_url
    )
  end
end
