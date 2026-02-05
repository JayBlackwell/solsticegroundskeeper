# frozen_string_literal: true

class ReportPolicy < ApplicationPolicy
  # Anyone can view and generate reports
  def index?
    true
  end

  def show?
    true
  end

  def labor?
    true
  end

  def equipment_utilization?
    true
  end

  def safety_compliance?
    true
  end

  # Crew leaders and above can create saved reports
  def new?
    create?
  end

  def create?
    return false unless user.employee

    user.employee.crew_leader? ||
      user.employee.assistant_superintendent? ||
      user.employee.superintendent? ||
      user.employee.admin?
  end

  # Report creator or superintendent+ can edit
  def edit?
    update?
  end

  def update?
    return false unless user.employee

    # Creator can edit if crew leader+
    if record.created_by_id == user.id
      return user.employee.crew_leader? ||
             user.employee.assistant_superintendent? ||
             user.employee.superintendent? ||
             user.employee.admin?
    end

    # Superintendent and admin can edit any report
    user.employee.superintendent? || user.employee.admin?
  end

  # Only superintendent+ can delete
  def destroy?
    return false unless user.employee

    user.employee.superintendent? || user.employee.admin?
  end
end
