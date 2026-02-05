class SafetyCardItem < ApplicationRecord
  # Associations
  belongs_to :safety_card
  belongs_to :checked_by, class_name: "User", foreign_key: :checked_by_id, optional: true

  # Validations
  validates :safety_card_id, presence: true
  validates :item_text, presence: true, length: { maximum: 500 }
  validates :sequence_order, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Scopes
  scope :for_safety_card, ->(safety_card_id) { where(safety_card_id: safety_card_id) }
  scope :checked, -> { where(is_checked: true) }
  scope :unchecked, -> { where(is_checked: false) }
  scope :ordered, -> { order(sequence_order: :asc, created_at: :asc) }

  # Callbacks
  after_save :update_safety_card_counts
  after_destroy :update_safety_card_counts

  # Instance methods
  def check!(user = nil)
    update(is_checked: true, checked_by: user, checked_at: Time.current)
  end

  def uncheck!
    update(is_checked: false, checked_by: nil, checked_at: nil)
  end

  def toggle_check!(user = nil)
    if is_checked?
      uncheck!
    else
      check!(user)
    end
  end

  private

  def update_safety_card_counts
    safety_card.update_item_counts
  end
end
