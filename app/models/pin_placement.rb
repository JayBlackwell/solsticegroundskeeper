class PinPlacement < ApplicationRecord
  belongs_to :pin_location

  # Validations
  validates :placement_date, presence: true
  validates :hole_number, presence: true, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 18 }
  validates :pin_location_id, uniqueness: { scope: [:placement_date, :hole_number], message: "already has a placement for this hole on this date" }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_date, ->(date) { where(placement_date: date) }
  scope :ordered, -> { order(hole_number: :asc) }
end
