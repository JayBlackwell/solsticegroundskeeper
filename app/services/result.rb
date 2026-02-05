# frozen_string_literal: true

# Result object for service layer
# This is extracted from BaseService so it can be used independently
class Result
  attr_reader :data, :error, :message

  def initialize(success:, data: {}, error: nil, message: nil)
    @success = success
    @data = data
    @error = error
    @message = message
  end

  def success?
    @success
  end

  def failure?
    !@success
  end

  # Allow raising errors from result
  def value!
    raise error if failure?

    data
  end

  # Class methods for convenience
  def self.success(data: {}, message: nil)
    new(success: true, data: data, message: message)
  end

  def self.failure(error:, data: {})
    new(success: false, error: error, data: data)
  end
end
