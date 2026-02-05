class Certification < ApplicationRecord
  # Associations
  has_many :employee_certifications, dependent: :destroy
  has_many :employees, through: :employee_certifications

  # Validations
  validates :name, presence: true, uniqueness: true, length: { maximum: 200 }
  validates :certification_type, length: { maximum: 50 }, allow_blank: true
  validates :validity_period_days, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :requires_renewal, -> { where(requires_renewal: true) }
  scope :by_type, ->(type) { where(certification_type: type) }
  scope :ordered, -> { order(name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end

  def calculate_expiration_date(issue_date)
    return nil unless requires_renewal? && validity_period_days
    issue_date + validity_period_days.days
  end
end
