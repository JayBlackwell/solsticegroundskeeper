# frozen_string_literal: true

class JobPolicy < ApplicationPolicy
  def index?
    true # All authenticated users can view jobs
  end

  def show?
    true
  end

  def create?
    user.employee&.crew_leader? || user.employee&.assistant_superintendent? ||
      user.employee&.superintendent? || user.employee&.admin?
  end

  def update?
    create? # Same permissions as create
  end

  def destroy?
    user.employee&.superintendent? || user.employee&.admin?
  end

  def assign?
    create?
  end

  def start?
    # Employees can start jobs assigned to them
    return true if record.assigned_to_id == user.employee&.id

    # Supervisors and above can start any job
    create?
  end

  def complete?
    start? # Same permissions as start
  end

  class Scope < Scope
    def resolve
      scope.all
    end
  end
end
