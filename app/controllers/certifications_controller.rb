# frozen_string_literal: true

class CertificationsController < ApplicationController
  before_action :set_certification, only: [ :show, :edit, :update, :destroy ]

  def index
    @pagy, @certifications = pagy(
      Certification.includes(:employees).ordered,
      items: 20
    )

    @certifications_by_status = {
      active: Certification.active.count,
      expired: Certification.expired.count,
      expiring_soon: Certification.expiring_soon.count,
      total: Certification.count
    }
  end

  def show
    @pagy, @employee_certifications = pagy(
      @certification.employee_certifications
                    .includes(:employee)
                    .order(obtained_at: :desc),
      items: 20
    )
  end

  def new
    @certification = Certification.new
  end

  def create
    result = Safety::CreateCertificationService.call(
      certification_params: certification_params,
      created_by: current_user
    )

    if result.success?
      redirect_to certification_path(result.data[:certification]), notice: "Certification created successfully."
    else
      @certification = result.data[:certification]
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @certification
  end

  def update
    authorize @certification

    result = Safety::UpdateCertificationService.call(
      certification: @certification,
      certification_params: certification_params,
      updated_by: current_user
    )

    if result.success?
      redirect_to certification_path(@certification), notice: "Certification updated successfully."
    else
      flash.now[:alert] = result.error
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @certification

    if @certification.soft_delete
      redirect_to certifications_path, notice: "Certification deleted successfully."
    else
      redirect_to certifications_path, alert: "Failed to delete certification."
    end
  end

  private

  def set_certification
    @certification = Certification.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to certifications_path, alert: "Certification not found."
  end

  def certification_params
    params.require(:certification).permit(
      :name,
      :description,
      :issuing_organization,
      :validity_period_days,
      :is_required
    )
  end
end
