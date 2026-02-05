class Equipment < ApplicationRecord
  # Associations
  belongs_to :equipment_category, optional: true
  has_many :work_orders, dependent: :restrict_with_error
  has_many :equipment_hour_readings, dependent: :destroy
  has_many :fuel_entries, dependent: :destroy
  has_many :applications, dependent: :nullify
  has_many :job_equipment, dependent: :destroy
  has_many :jobs, through: :job_equipment

  # Enums
  enum status: { available: 0, in_use: 1, maintenance: 2, out_of_service: 3 }

  # Validations
  validates :name, presence: true, length: { maximum: 200 }
  validates :equipment_number, presence: true, uniqueness: true, length: { maximum: 50 }
  validates :nickname, length: { maximum: 100 }, allow_blank: true
  validates :manufacturer, length: { maximum: 100 }, allow_blank: true
  validates :model, length: { maximum: 100 }, allow_blank: true
  validates :serial_number, length: { maximum: 100 }, allow_blank: true
  validates :year, numericality: { only_integer: true, greater_than: 1900, less_than_or_equal_to: 2100 }, allow_nil: true
  validates :current_hours, numericality: { greater_than_or_equal_to: 0 }
  validates :starting_hours, numericality: { greater_than_or_equal_to: 0 }
  validates :fuel_capacity_gallons, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :height_of_cut, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :service_interval_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :fuel_type, length: { maximum: 20 }, allow_blank: true
  validates :hoc_unit, length: { maximum: 10 }, allow_blank: true
  validates :maintenance_status, length: { maximum: 20 }, allow_blank: true
  validates :color, format: { with: /\A#[0-9A-F]{6}\z/i }, allow_blank: true
  validates :sort_order, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :status, presence: true
  validates :photo_url, length: { maximum: 500 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :favorites, -> { where(is_favorite: true) }
  scope :on_display_board, -> { where(show_on_display_board: true) }
  scope :tracking_hours, -> { where(track_hours: true) }
  scope :by_category, ->(category_id) { where(equipment_category_id: category_id) }
  scope :by_status, ->(status) { where(status: status) }
  scope :by_maintenance_status, ->(status) { where(maintenance_status: status) }
  scope :needs_service, -> { where("next_service_due_date <= ?", Date.current) }
  scope :service_soon, -> { where("next_service_due_date BETWEEN ? AND ?", Date.current, 7.days.from_now) }
  scope :by_fuel_type, ->(fuel_type) { where(fuel_type: fuel_type) }
  scope :ordered, -> { order(sort_order: :asc, name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end

  def display_name
    nickname.presence || name
  end

  def service_due?
    return false unless next_service_due_date
    next_service_due_date <= Date.current
  end

  def service_soon?
    return false unless next_service_due_date
    next_service_due_date.between?(Date.current, 7.days.from_now.to_date)
  end

  def hours_until_service
    return nil unless service_interval_hours && current_hours && last_service_date
    service_interval_hours - (current_hours - starting_hours)
  end

  def update_current_hours(new_hours)
    update(current_hours: new_hours) if new_hours > current_hours
  end

  def total_hours_logged
    current_hours - starting_hours
  end

  def fuel_efficiency
    return nil unless fuel_entries.any? && track_hours

    total_fuel = fuel_entries.sum(:gallons)
    hours = total_hours_logged
    return nil if hours.zero?

    (total_fuel / hours).round(2)
  end
end
