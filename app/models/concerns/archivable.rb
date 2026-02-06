# frozen_string_literal: true

module Archivable
  extend ActiveSupport::Concern

  included do
    # Note: Models using this concern should have archived_at and archived_by_id columns
    belongs_to :archived_by, class_name: "User", optional: true

    # Scopes
    scope :archived, -> { where.not(archived_at: nil) }
    scope :unarchived, -> { where(archived_at: nil) }
    scope :archived_between, ->(start_date, end_date) { archived.where(archived_at: start_date..end_date) }
    scope :archived_by_user, ->(user) { archived.where(archived_by_id: user.id) }
  end

  # Archive the record
  def archive(archived_by: nil)
    update(
      archived_at: Time.current,
      archived_by: archived_by || Current.user
    )
  end

  # Unarchive the record
  def unarchive
    update(
      archived_at: nil,
      archived_by_id: nil
    )
  end

  # Check if record is archived
  def archived?
    archived_at.present?
  end

  # Check if record is active (not archived)
  def active?
    archived_at.nil?
  end

  # Get the name of the user who archived this record
  def archived_by_name
    archived_by&.full_name || "Unknown"
  end

  # Get days since archived
  def days_since_archived
    return nil unless archived?

    ((Time.current - archived_at) / 1.day).round
  end

  # Check if archived longer than specified days
  def archived_longer_than?(days)
    return false unless archived?

    archived_at < days.days.ago
  end

  class_methods do
    # Archive all records matching conditions
    def archive_all(archived_by: nil)
      unarchived.update_all(
        archived_at: Time.current,
        archived_by_id: archived_by&.id || Current.user&.id
      )
    end

    # Unarchive all records matching conditions
    def unarchive_all
      archived.update_all(
        archived_at: nil,
        archived_by_id: nil
      )
    end

    # Get count of archived vs unarchived records
    def archive_stats
      {
        total: count,
        archived: archived.count,
        unarchived: unarchived.count
      }
    end

    # Find records archived by a specific user
    def find_archived_by(user)
      archived.where(archived_by: user)
    end

    # Auto-archive old records based on a date field
    def auto_archive_old_records(date_field:, older_than:, archived_by: nil)
      # Validate that date_field is an actual column to prevent SQL injection
      unless column_names.include?(date_field.to_s)
        raise ArgumentError, "Invalid date_field: #{date_field}"
      end

      unarchived
        .where(arel_table[date_field].lt(older_than))
        .find_each do |record|
          record.archive(archived_by: archived_by)
        end
    end
  end
end
