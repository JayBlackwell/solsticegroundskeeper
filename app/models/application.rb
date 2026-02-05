class Application < ApplicationRecord
  # Associations
  belongs_to :applied_by, class_name: "Employee", foreign_key: :applied_by_id, optional: true
  belongs_to :recorded_by, class_name: "User", foreign_key: :recorded_by_id, optional: true
  belongs_to :equipment, optional: true
  has_many :application_products, dependent: :destroy

  # Validations
  validates :application_date, presence: true
  validates :application_type, presence: true, length: { maximum: 30 }
  validates :area_name, length: { maximum: 200 }, allow_blank: true
  validates :area_size, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :area_unit, length: { maximum: 20 }
  validates :temperature_f, numericality: { greater_than_or_equal_to: -50, less_than_or_equal_to: 150 }, allow_nil: true
  validates :wind_speed_mph, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :wind_direction, length: { maximum: 10 }, allow_blank: true
  validates :humidity_percent, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :on_date, ->(date) { where(application_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(application_date: start_date..end_date) }
  scope :by_type, ->(type) { where(application_type: type) }
  scope :by_area, ->(area_name) { where(area_name: area_name) }
  scope :by_applicator, ->(employee_id) { where(applied_by_id: employee_id) }
  scope :with_equipment, ->(equipment_id) { where(equipment_id: equipment_id) }
  scope :fertilizer, -> { where(application_type: "fertilizer") }
  scope :pesticide, -> { where(application_type: "pesticide") }
  scope :fungicide, -> { where(application_type: "fungicide") }
  scope :herbicide, -> { where(application_type: "herbicide") }
  scope :ordered, -> { order(application_date: :desc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def product_count
    application_products.count
  end

  def total_product_amount
    application_products.sum(:total_amount)
  end

  def area_coverage
    return nil unless area_size && area_unit
    "#{area_size} #{area_unit}"
  end
end
