class EmployeeCertification < ApplicationRecord
  # Associations
  belongs_to :employee
  belongs_to :certification

  # Validations
  validates :employee_id, presence: true
  validates :certification_id, presence: true
  validates :issue_date, presence: true
  validates :certification_number, length: { maximum: 100 }, allow_blank: true
  validates :status, presence: true, length: { maximum: 20 }
  validates :document_url, length: { maximum: 500 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_employee, ->(employee_id) { where(employee_id: employee_id) }
  scope :for_certification, ->(certification_id) { where(certification_id: certification_id) }
  scope :by_status, ->(status) { where(status: status) }
  scope :active, -> { where(status: "active", is_expired: false) }
  scope :expired, -> { where(is_expired: true) }
  scope :expiring_soon, -> { where("expiration_date BETWEEN ? AND ?", Date.current, 30.days.from_now) }
  scope :ordered, -> { order(expiration_date: :asc) }

  # Callbacks
  before_save :check_expiration

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def expired?
    return false unless expiration_date
    expiration_date < Date.current
  end

  def expiring_soon?(days = 30)
    return false unless expiration_date
    expiration_date.between?(Date.current, days.days.from_now.to_date)
  end

  def days_until_expiration
    return nil unless expiration_date
    (expiration_date - Date.current).to_i
  end

  def renew!(new_issue_date, new_expiration_date = nil)
    update(
      issue_date: new_issue_date,
      expiration_date: new_expiration_date || certification.calculate_expiration_date(new_issue_date),
      status: "active",
      is_expired: false
    )
  end

  def mark_expired!
    update(is_expired: true, status: "expired")
  end

  private

  def check_expiration
    if expiration_date && expiration_date < Date.current
      self.is_expired = true
      self.status = "expired" if status == "active"
    elsif is_expired && expiration_date && expiration_date >= Date.current
      self.is_expired = false
    end
  end
end
