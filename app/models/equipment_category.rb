class EquipmentCategory < ApplicationRecord
  # Associations
  has_many :equipment, dependent: :nullify

  # Validations
  validates :name, presence: true, uniqueness: true, length: { maximum: 100 }
  validates :color, format: { with: /\A#[0-9A-F]{6}\z/i }, allow_blank: true
  validates :sort_order, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :ordered, -> { order(sort_order: :asc, name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end
end
