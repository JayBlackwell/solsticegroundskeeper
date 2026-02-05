class GeoNote < ApplicationRecord
  # Associations
  belongs_to :created_by, class_name: "User", foreign_key: :created_by_id, optional: true
  belongs_to :resolved_by, class_name: "User", foreign_key: :resolved_by_id, optional: true

  # Validations
  validates :title, presence: true, length: { maximum: 200 }
  validates :latitude, presence: true, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }
  validates :longitude, presence: true, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }
  validates :location_name, length: { maximum: 200 }, allow_blank: true
  validates :photo_url, length: { maximum: 500 }, allow_blank: true
  validates :issue_type, length: { maximum: 50 }, allow_blank: true
  validates :status, presence: true, length: { maximum: 20 }
  validates :read_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :by_status, ->(status) { where(status: status) }
  scope :open, -> { where(status: "open") }
  scope :resolved, -> { where(status: "resolved") }
  scope :in_progress, -> { where(status: "in_progress") }
  scope :by_issue_type, ->(type) { where(issue_type: type) }
  scope :on_display_board, -> { where(show_on_display_board: true) }
  scope :near_location, ->(lat, lng, distance_km = 1) {
    # Simple bounding box search (for more accuracy, use PostGIS)
    lat_delta = distance_km / 111.0 # roughly 111km per degree latitude
    lng_delta = distance_km / (111.0 * Math.cos(lat * Math::PI / 180))

    where(
      "latitude BETWEEN ? AND ? AND longitude BETWEEN ? AND ?",
      lat - lat_delta, lat + lat_delta,
      lng - lng_delta, lng + lng_delta
    )
  }
  scope :ordered, -> { order(created_at: :desc) }
  scope :most_read, -> { order(read_count: :desc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def resolve!(user = nil)
    update(status: "resolved", resolved_at: Time.current, resolved_by: user)
  end

  def reopen!
    update(status: "open", resolved_at: nil, resolved_by: nil)
  end

  def mark_in_progress!
    update(status: "in_progress")
  end

  def increment_read_count!
    increment!(:read_count)
  end

  def coordinates
    [ latitude, longitude ]
  end

  def resolved?
    status == "resolved"
  end

  def open?
    status == "open"
  end

  def in_progress?
    status == "in_progress"
  end
end
