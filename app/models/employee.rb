class Employee < ApplicationRecord
  # Associations
  belongs_to :user, optional: true
  belongs_to :department, optional: true
  belongs_to :team, optional: true
  belongs_to :current_job, class_name: "Job", optional: true

  has_many :time_entries, dependent: :destroy
  has_many :jobs, dependent: :nullify
  has_many :assigned_jobs, class_name: "Job", foreign_key: :assigned_by_id, dependent: :nullify
  has_many :work_orders, foreign_key: :assigned_to_id, dependent: :nullify
  has_many :equipment_hour_readings, foreign_key: :recorded_by_id, dependent: :nullify
  has_many :fuel_entries, foreign_key: :recorded_by_id, dependent: :nullify
  has_many :safety_card_signatures, dependent: :destroy
  has_many :employee_certifications, dependent: :destroy
  has_many :certifications, through: :employee_certifications
  has_many :applications, foreign_key: :applied_by_id, dependent: :nullify
  has_many :overtime_rules, dependent: :destroy
  has_many :employee_schedules, dependent: :destroy
  has_many :shift_templates, dependent: :destroy
  has_one :managed_department, class_name: "Department", foreign_key: :manager_id, dependent: :nullify

  # Enums
  enum role: { crew_member: 0, crew_leader: 1, assistant_superintendent: 2, superintendent: 3, admin: 4 }
  enum status: { active: 0, inactive: 1, terminated: 2, on_leave: 3 }

  # Validations
  validates :employee_number, presence: true, uniqueness: true, length: { maximum: 50 }
  validates :first_name, presence: true, length: { maximum: 100 }
  validates :last_name, presence: true, length: { maximum: 100 }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true, length: { maximum: 255 }
  validates :role, presence: true
  validates :status, presence: true
  validates :kiosk_pin, length: { maximum: 6 }, allow_blank: true

  # Scopes
  default_scope { where(deleted_at: nil) }
  scope :active, -> { where(status: :active) }
  scope :inactive, -> { where(status: [ :inactive, :terminated, :on_leave ]) }
  scope :with_mobile_access, -> { where(mobile_app_access: true) }
  scope :with_kiosk_access, -> { where(kiosk_access: true) }
  scope :on_display_board, -> { where(show_on_display_board: true) }
  scope :clocked_in, -> { where.not(clocked_in_at: nil) }
  scope :by_department, ->(department_id) { where(department_id: department_id) }
  scope :by_team, ->(team_id) { where(team_id: team_id) }

  # Instance methods
  def full_name
    "#{first_name} #{last_name}"
  end

  def clocked_in?
    clocked_in_at.present?
  end

  def clock_in(job: nil)
    update(clocked_in_at: Time.current, current_job_id: job&.id)
  end

  def clock_out
    update(clocked_in_at: nil, current_job_id: nil)
  end

  def current_time_entry
    time_entries.open_entries.order(clock_in_at: :desc).first
  end

  def soft_delete
    update(deleted_at: Time.current, status: :terminated)
  end

  def restore
    update(deleted_at: nil, status: :active)
  end
end
