class Task < ApplicationRecord
  # Associations
  belongs_to :task_group, optional: true
  has_many :jobs, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, length: { maximum: 200 }
  validates :short_name, length: { maximum: 50 }, allow_blank: true
  validates :subgroup, length: { maximum: 100 }, allow_blank: true
  validates :estimated_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :recurrence_pattern, length: { maximum: 50 }, allow_blank: true
  validates :color, format: { with: /\A#[0-9A-F]{6}\z/i }, allow_blank: true
  validates :sort_order, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :season_start_month, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 12 }, allow_nil: true
  validates :season_end_month, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 12 }, allow_nil: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :favorites, -> { where(is_favorite: true) }
  scope :recurring, -> { where(is_recurring: true) }
  scope :seasonal, -> { where(is_seasonal: true) }
  scope :in_season, ->(month = Time.current.month) {
    where(is_seasonal: true)
      .where("season_start_month <= ? AND season_end_month >= ?", month, month)
  }
  scope :by_group, ->(task_group_id) { where(task_group_id: task_group_id) }
  scope :by_subgroup, ->(subgroup) { where(subgroup: subgroup) }
  scope :ordered, -> { order(sort_order: :asc, name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end

  def display_name
    short_name.presence || name
  end

  def in_season?(date = Date.current)
    return true unless is_seasonal?
    return false unless season_start_month && season_end_month

    month = date.month
    if season_start_month <= season_end_month
      month >= season_start_month && month <= season_end_month
    else
      # Handles seasons that cross year boundary (e.g., Nov-Mar)
      month >= season_start_month || month <= season_end_month
    end
  end
end
