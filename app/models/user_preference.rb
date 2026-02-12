class UserPreference < ApplicationRecord
  belongs_to :user

  validates :preference_key, presence: true, uniqueness: { scope: :user_id }

  # Get preference value for a user
  def self.get(user, key, default = nil)
    pref = find_by(user: user, preference_key: key)
    pref&.preference_value || default
  end

  # Set preference value for a user
  def self.set(user, key, value)
    pref = find_or_initialize_by(user: user, preference_key: key)
    pref.preference_value = value.to_s
    pref.save
  end
end
