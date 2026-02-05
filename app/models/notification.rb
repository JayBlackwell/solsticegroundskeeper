class Notification < ApplicationRecord
  # Associations
  belongs_to :user
  belongs_to :notifiable, polymorphic: true, optional: true

  # Validations
  validates :user_id, presence: true
  validates :notification_type, presence: true, length: { maximum: 50 }
  validates :title, presence: true, length: { maximum: 200 }
  validates :notifiable_type, length: { maximum: 100 }, allow_blank: true

  # Scopes
  scope :for_user, ->(user_id) { where(user_id: user_id) }
  scope :by_type, ->(type) { where(notification_type: type) }
  scope :read, -> { where(is_read: true) }
  scope :unread, -> { where(is_read: false) }
  scope :recent, -> { where("created_at >= ?", 30.days.ago) }
  scope :ordered, -> { order(created_at: :desc) }

  # Instance methods
  def mark_as_read!
    update(is_read: true, read_at: Time.current)
  end

  def mark_as_unread!
    update(is_read: false, read_at: nil)
  end

  def read?
    is_read
  end

  def unread?
    !is_read
  end

  # Class methods
  def self.mark_all_as_read_for_user(user_id)
    where(user_id: user_id, is_read: false).update_all(is_read: true, read_at: Time.current)
  end

  def self.delete_old_notifications(days = 90)
    where("created_at < ?", days.days.ago).delete_all
  end
end
