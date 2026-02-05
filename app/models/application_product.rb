class ApplicationProduct < ApplicationRecord
  # Associations
  belongs_to :application

  # Validations
  validates :application_id, presence: true
  validates :product_name, presence: true, length: { maximum: 200 }
  validates :epa_registration_number, length: { maximum: 50 }, allow_blank: true
  validates :product_type, length: { maximum: 30 }, allow_blank: true
  validates :rate, presence: true, numericality: { greater_than: 0 }
  validates :rate_unit, length: { maximum: 30 }, allow_blank: true
  validates :total_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :active_ingredient, length: { maximum: 200 }, allow_blank: true
  validates :active_ingredient_percentage, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true

  # Scopes
  scope :for_application, ->(application_id) { where(application_id: application_id) }
  scope :by_product_type, ->(type) { where(product_type: type) }
  scope :by_product_name, ->(name) { where("product_name ILIKE ?", "%#{name}%") }
  scope :ordered, -> { order(created_at: :asc) }

  # Instance methods
  def full_product_description
    parts = [ product_name ]
    parts << "(#{active_ingredient})" if active_ingredient.present?
    parts << "EPA ##{epa_registration_number}" if epa_registration_number.present?
    parts.join(" ")
  end

  def application_rate_description
    return nil unless rate && rate_unit
    "#{rate} #{rate_unit}"
  end
end
