class DailyNote < ApplicationRecord
  # Associations
  belongs_to :created_by, class_name: "User", foreign_key: :created_by_id, optional: true

  # Validations
  validates :content, presence: true
  validates :note_type, length: { maximum: 20 }
  validates :title, length: { maximum: 200 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :on_date, ->(date) { where(note_date: date) }
  scope :between_dates, ->(start_date, end_date) { where(note_date: start_date..end_date) }
  scope :by_type, ->(type) { where(note_type: type) }
  scope :pinned, -> { where(is_pinned: true) }
  scope :on_display_board, -> { where(show_on_display_board: true) }
  scope :ordered, -> { order(is_pinned: :desc, note_date: :desc, created_at: :desc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current)
  end

  def restore
    update(deleted_at: nil)
  end

  def pin!
    update(is_pinned: true)
  end

  def unpin!
    update(is_pinned: false)
  end

  def toggle_pin!
    update(is_pinned: !is_pinned)
  end

  def show_on_board!
    update(show_on_display_board: true)
  end

  def hide_from_board!
    update(show_on_display_board: false)
  end

  def display_title
    title.presence || "Note from #{note_date}"
  end
end
