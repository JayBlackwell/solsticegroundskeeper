class SafetyCardSignature < ApplicationRecord
  # Associations
  belongs_to :safety_card
  belongs_to :employee

  # Validations
  validates :safety_card_id, presence: true
  validates :employee_id, presence: true
  validates :signed_at, presence: true
  validates :signature_data, length: { maximum: 5000 }, allow_blank: true
  validates :employee_id, uniqueness: { scope: :safety_card_id, message: "has already signed this safety card" }

  # Scopes
  scope :for_safety_card, ->(safety_card_id) { where(safety_card_id: safety_card_id) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }
  scope :on_date, ->(date) { where("DATE(signed_at) = ?", date) }
  scope :between_dates, ->(start_date, end_date) { where(signed_at: start_date..end_date) }
  scope :ordered, -> { order(signed_at: :desc) }
end
