class MowEntry < ApplicationRecord
  belongs_to :mow_pattern

  # Validations
  validates :mow_date, presence: true
  validates :direction, presence: true, inclusion: {
    in: %w[north south east west northeast northwest southeast southwest vertical horizontal diagonal checkerboard],
    message: "%{value} is not a valid mow direction"
  }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_date, ->(date) { where(mow_date: date) }
  scope :ordered, -> { order(mow_date: :desc) }
  scope :recent, -> { order(mow_date: :desc).limit(10) }

  # Display-friendly direction
  def direction_display
    direction.titleize
  end
end
