# frozen_string_literal: true

module Trackable
  extend ActiveSupport::Concern

  included do
    # Associations for tracking who created/updated records
    # Note: Models using this concern should have created_by_id and updated_by_id columns
    belongs_to :created_by, class_name: "User", optional: true
    belongs_to :updated_by, class_name: "User", optional: true

    # Callbacks to automatically set created_by and updated_by
    before_create :set_created_by
    before_update :set_updated_by

    # Scopes
    scope :created_by_user, ->(user) { where(created_by_id: user.id) }
    scope :updated_by_user, ->(user) { where(updated_by_id: user.id) }
    scope :created_between, ->(start_date, end_date) { where(created_at: start_date..end_date) }
    scope :updated_between, ->(start_date, end_date) { where(updated_at: start_date..end_date) }
  end

  # Get the name of the user who created this record
  def created_by_name
    created_by&.full_name || "Unknown"
  end

  # Get the name of the user who last updated this record
  def updated_by_name
    updated_by&.full_name || "Unknown"
  end

  # Check if record was created by a specific user
  def created_by?(user)
    created_by_id == user&.id
  end

  # Check if record was last updated by a specific user
  def updated_by?(user)
    updated_by_id == user&.id
  end

  private

  # Set created_by from current user
  def set_created_by
    self.created_by_id ||= Current.user&.id if respond_to?(:created_by_id=)
  end

  # Set updated_by from current user
  def set_updated_by
    self.updated_by_id = Current.user&.id if respond_to?(:updated_by_id=)
  end

  class_methods do
    # Find all records created by a user
    def created_by(user)
      where(created_by: user)
    end

    # Find all records updated by a user
    def updated_by(user)
      where(updated_by: user)
    end

    # Get creation statistics for a date range
    def creation_stats(start_date, end_date)
      created_between(start_date, end_date)
        .group(:created_by_id)
        .count
    end

    # Get update statistics for a date range
    def update_stats(start_date, end_date)
      updated_between(start_date, end_date)
        .group(:updated_by_id)
        .count
    end
  end
end
