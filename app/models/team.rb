class Team < ApplicationRecord
  # Associations
  belongs_to :department
  has_many :employees, dependent: :nullify

  # Validations
  validates :name, presence: true, length: { maximum: 100 }
  validates :department_id, presence: true
  validates :color, format: { with: /\A#[0-9A-F]{6}\z/i }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :by_department, ->(department_id) { where(department_id: department_id) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end
end
