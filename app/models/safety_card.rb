class SafetyCard < ApplicationRecord
  # Associations
  belongs_to :created_by, class_name: "User", foreign_key: :created_by_id, optional: true
  has_many :safety_card_items, dependent: :destroy
  has_many :safety_card_signatures, dependent: :destroy
  has_many :employees, through: :safety_card_signatures

  # Nested attributes
  accepts_nested_attributes_for :safety_card_items, allow_destroy: true

  # Validations
  validates :title, presence: true, length: { maximum: 200 }
  validates :card_date, presence: true
  validates :status, presence: true, length: { maximum: 20 }
  validates :total_items, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :completed_items, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :for_date, ->(date) { where(card_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(card_date: start_date..end_date) }
  scope :by_status, ->(status) { where(status: status) }
  scope :draft, -> { where(status: "draft") }
  scope :active, -> { where(status: "active") }
  scope :completed, -> { where(is_completed: true) }
  scope :not_completed, -> { where(is_completed: false) }
  scope :ordered, -> { order(card_date: :desc, created_at: :desc) }

  # Callbacks
  before_save :update_completion_status

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def publish!
    update(status: "active")
  end

  def complete!
    update(is_completed: true, completed_at: Time.current, status: "completed")
  end

  def update_item_counts
    items = safety_card_items
    self.total_items = items.count
    self.completed_items = items.where(is_checked: true).count
    save
  end

  def completion_percentage
    return 0 if total_items.zero?
    ((completed_items.to_f / total_items) * 100).round(0)
  end

  def all_items_checked?
    total_items > 0 && completed_items == total_items
  end

  def signature_count
    safety_card_signatures.count
  end

  def signed_by?(employee)
    safety_card_signatures.exists?(employee: employee)
  end

  def draft?
    status == "draft"
  end

  def active?
    status == "active"
  end

  def completed?
    status == "completed"
  end

  private

  def update_completion_status
    if all_items_checked? && !is_completed
      self.is_completed = true
      self.completed_at = Time.current
      self.status = "completed" unless status == "completed"
    elsif !all_items_checked? && is_completed
      self.is_completed = false
      self.completed_at = nil
    end
  end
end
