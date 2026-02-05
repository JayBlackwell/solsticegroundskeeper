class Department < ApplicationRecord
  # Associations
  belongs_to :manager, class_name: "Employee", optional: true
  has_many :teams, dependent: :restrict_with_error
  has_many :employees, dependent: :restrict_with_error

  # Validations
  validates :name, presence: true, length: { maximum: 100 }
  validates :code, uniqueness: true, allow_blank: true, length: { maximum: 20 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :with_manager, -> { where.not(manager_id: nil) }

  # Soft delete
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end
end
