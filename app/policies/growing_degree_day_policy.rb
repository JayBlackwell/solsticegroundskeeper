# frozen_string_literal: true

class GrowingDegreeDayPolicy < ApplicationPolicy
  # Anyone can view GDD data
  def index?
    true
  end

  def dashboard?
    true
  end

  # Crew leaders and above can trigger GDD calculations
  def calculate?
    return false unless user.employee

    user.employee.crew_leader? ||
      user.employee.assistant_superintendent? ||
      user.employee.superintendent? ||
      user.employee.admin?
  end
end
