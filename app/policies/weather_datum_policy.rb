# frozen_string_literal: true

class WeatherDatumPolicy < ApplicationPolicy
  # Anyone can view weather data
  def index?
    true
  end

  def show?
    true
  end

  # Crew leaders and above can create weather entries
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

  # Creator or superintendent+ can edit
  def edit?
    update?
  end

  def update?
    return false unless user.employee

    # Creator can edit if crew leader+
    if record.recorded_by_id == user.id
      return user.employee.crew_leader? ||
             user.employee.assistant_superintendent? ||
             user.employee.superintendent? ||
             user.employee.admin?
    end

    # Superintendent and admin can edit any weather data
    user.employee.superintendent? || user.employee.admin?
  end

  # Only superintendent+ can delete
  def destroy?
    return false unless user.employee

    user.employee.superintendent? || user.employee.admin?
  end
end
