# frozen_string_literal: true

# Current class for storing request-specific attributes
# This is a thread-safe way to store the current user and other request-specific data
class Current < ActiveSupport::CurrentAttributes
  attribute :user
  attribute :request_id
  attribute :user_agent
  attribute :ip_address
end
