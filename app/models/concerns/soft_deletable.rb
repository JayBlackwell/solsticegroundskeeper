# frozen_string_literal: true

module SoftDeletable
  extend ActiveSupport::Concern

  included do
    # Default scope to exclude soft-deleted records
    default_scope { where(deleted_at: nil) }

    # Scope to include soft-deleted records
    scope :with_deleted, -> { unscope(where: :deleted_at) }
    scope :only_deleted, -> { unscope(where: :deleted_at).where.not(deleted_at: nil) }
    scope :deleted_before, ->(time) { unscope(where: :deleted_at).where("deleted_at < ?", time) }
    scope :deleted_after, ->(time) { unscope(where: :deleted_at).where("deleted_at > ?", time) }
  end

  # Soft delete the record
  def soft_delete
    update_column(:deleted_at, Time.current)
  end

  # Restore a soft-deleted record
  def restore
    update_column(:deleted_at, nil)
  end

  # Check if record is soft-deleted
  def deleted?
    deleted_at.present?
  end

  # Permanently delete the record (use with caution)
  def destroy_permanently!
    really_destroy!
  end

  class_methods do
    # Soft delete all records matching conditions
    def soft_delete_all
      update_all(deleted_at: Time.current)
    end

    # Restore all soft-deleted records matching conditions
    def restore_all
      only_deleted.update_all(deleted_at: nil)
    end

    # Permanently delete all soft-deleted records older than specified time
    def purge_deleted_records(older_than: 90.days.ago)
      only_deleted.deleted_before(older_than).each(&:destroy_permanently!)
    end
  end
end
