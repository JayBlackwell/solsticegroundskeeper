# frozen_string_literal: true

class SafetyCardPolicy < ApplicationPolicy
  # Anyone can view safety cards
  def index?
    true
  end

  def show?
    true
  end

  # Crew leaders and above can create safety cards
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

  # Only creator (if crew leader+) or superintendent+ can edit
  def edit?
    update?
  end

  def update?
    return false unless user.employee
    return false unless record.draft? # Can only edit drafts

    # Record creator can edit if they're crew leader+
    if record.created_by_id == user.id
      return user.employee.crew_leader? ||
             user.employee.assistant_superintendent? ||
             user.employee.superintendent? ||
             user.employee.admin?
    end

    # Superintendent and admin can edit anyone's safety cards
    user.employee.superintendent? || user.employee.admin?
  end

  # Only superintendent+ can delete
  def destroy?
    return false unless user.employee
    return false unless record.draft? # Can only delete drafts

    user.employee.superintendent? || user.employee.admin?
  end

  # Crew leaders and above can publish
  def publish?
    return false unless user.employee
    return false unless record.draft? # Can only publish drafts

    user.employee.crew_leader? ||
      user.employee.assistant_superintendent? ||
      user.employee.superintendent? ||
      user.employee.admin?
  end

  # Anyone with an employee record can sign active cards
  def sign?
    return false unless user.employee
    return false unless record.active? # Can only sign active cards
    return false if record.signed_by?(user.employee) # Can't sign twice

    true
  end
end
