# frozen_string_literal: true

class EquipmentPolicy < ApplicationPolicy
  def index?
    true # All authenticated users can view equipment
  end

  def show?
    true
  end

  def create?
    # Only superintendent and admin can create equipment
    user.employee&.superintendent? || user.employee&.admin?
  end

  def update?
    # Superintendents and admins can edit equipment
    # Crew leaders can update status and hour meters
    return true if user.employee&.superintendent? || user.employee&.admin?

    user.employee&.crew_leader?
  end

  def destroy?
    # Only admin can deactivate equipment
    user.employee&.admin?
  end

  def record_hours?
    # Crew leaders and above can record hours
    user.employee&.crew_leader? || user.employee&.assistant_superintendent? ||
      user.employee&.superintendent? || user.employee&.admin?
  end

  def add_fuel?
    record_hours? # Same permissions as record_hours
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
