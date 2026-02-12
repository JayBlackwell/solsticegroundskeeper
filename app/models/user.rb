class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  has_one :employee, dependent: :nullify
  has_many :user_preferences, dependent: :destroy

  # Get navigation order preference
  def nav_order
    pref = UserPreference.get(self, 'nav_order')
    pref ? JSON.parse(pref) : default_nav_order
  end

  # Set navigation order preference
  def nav_order=(order)
    UserPreference.set(self, 'nav_order', order.to_json)
  end

  private

  def default_nav_order
    %w[workboard tasks employees equipment safety reports measurements turf_management time_clock display_board]
  end
end
