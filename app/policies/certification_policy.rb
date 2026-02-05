# frozen_string_literal: true

class CertificationPolicy < ApplicationPolicy
  # Anyone can view certifications
  def index?
    true
  end

  def show?
    true
  end

  # Superintendent and above can create certifications
  def new?
    create?
  end

  def create?
    return false unless user.employee

    user.employee.assistant_superintendent? ||
      user.employee.superintendent? ||
      user.employee.admin?
  end

  # Superintendent and above can edit certifications
  def edit?
    update?
  end

  def update?
    return false unless user.employee

    user.employee.assistant_superintendent? ||
      user.employee.superintendent? ||
      user.employee.admin?
  end

  # Only superintendent and admin can delete certifications
  def destroy?
    return false unless user.employee

    user.employee.superintendent? || user.employee.admin?
  end
end
