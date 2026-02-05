# frozen_string_literal: true

class EmployeePolicy < ApplicationPolicy
  def index?
    true # All authenticated users can view employees
  end

  def show?
    true
  end

  def create?
    # Only superintendent and admin can create employees
    user.employee&.superintendent? || user.employee&.admin?
  end

  def update?
    # Superintendents can edit any employee
    return true if user.employee&.superintendent? || user.employee&.admin?

    # Employees can update their own basic info
    user.employee&.id == record.id
  end

  def destroy?
    # Only admin can deactivate employees
    user.employee&.admin?
  end

  def clock_in?
    # Employees can clock themselves in
    return true if user.employee&.id == record.id

    # Supervisors and above can clock in anyone
    user.employee&.crew_leader? || user.employee&.assistant_superintendent? ||
      user.employee&.superintendent? || user.employee&.admin?
  end

  def clock_out?
    clock_in? # Same permissions as clock_in
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
