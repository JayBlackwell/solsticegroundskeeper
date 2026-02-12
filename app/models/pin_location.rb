class PinLocation < ApplicationRecord
  # Associations
  has_many :pin_placements, dependent: :destroy

  # Validations
  validates :name, presence: true, length: { maximum: 100 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :ordered, -> { order(name: :asc) }

  # Get the current pin placement for this location
  def current_placement(date = Date.current)
    pin_placements.where(deleted_at: nil).find_by(placement_date: date)
  end

  # Get all placements for a specific date
  def placements_for_date(date)
    pin_placements.where(deleted_at: nil, placement_date: date).order(hole_number: :asc)
  end
end
