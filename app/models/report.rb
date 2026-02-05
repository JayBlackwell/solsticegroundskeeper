class Report < ApplicationRecord
  # Associations
  belongs_to :created_by, class_name: "User", foreign_key: :created_by_id, optional: true
  has_many :report_schedules, dependent: :destroy

  # Validations
  validates :name, presence: true, length: { maximum: 200 }
  validates :report_type, presence: true, length: { maximum: 50 }
  validates :schedule_frequency, length: { maximum: 20 }, allow_blank: true
  validates :email_recipients, length: { maximum: 1000 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(is_active: true) }
  scope :by_type, ->(type) { where(report_type: type) }
  scope :scheduled, -> { where(is_scheduled: true) }
  scope :unscheduled, -> { where(is_scheduled: false) }
  scope :ordered, -> { order(name: :asc) }

  # Instance methods
  def soft_delete
    update(deleted_at: Time.current, is_active: false)
  end

  def restore
    update(deleted_at: nil, is_active: true)
  end

  def activate!
    update(is_active: true)
  end

  def deactivate!
    update(is_active: false)
  end

  def config
    return {} unless config_json
    JSON.parse(config_json)
  rescue JSON::ParserError
    {}
  end

  def config=(hash)
    self.config_json = hash.to_json
  end

  def recipients_list
    return [] unless email_recipients
    email_recipients.split(",").map(&:strip)
  end

  def add_recipient(email)
    current = recipients_list
    current << email unless current.include?(email)
    self.email_recipients = current.join(", ")
    save
  end

  def remove_recipient(email)
    current = recipients_list
    current.delete(email)
    self.email_recipients = current.join(", ")
    save
  end
end
