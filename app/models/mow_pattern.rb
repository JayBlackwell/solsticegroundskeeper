class MowPattern < ApplicationRecord
  # Associations
  has_many :mow_entries, dependent: :destroy

  # Validations
  validates :name, presence: true, length: { maximum: 100 }
  validates :area_type, inclusion: { in: %w[greens tees fairways roughs practice], allow_nil: true }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :ordered, -> { order(sort_order: :asc, name: :asc) }
  scope :for_area, ->(area_type) { where(area_type: area_type) }

  # Get the latest mow entry for this pattern
  def latest_entry
    mow_entries.where(deleted_at: nil).order(mow_date: :desc).first
  end

  # Get entry for a specific date
  def entry_for_date(date)
    mow_entries.where(deleted_at: nil).find_by(mow_date: date)
  end
end
