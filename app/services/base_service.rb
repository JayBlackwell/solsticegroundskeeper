# frozen_string_literal: true

# BaseService provides a standardized way to encapsulate business logic
# All service objects should inherit from this class
#
# Usage:
#   class MyService < BaseService
#     def call
#       # Your business logic here
#       return failure("Error message") if something_wrong?
#       return success(data: { user: @user })
#     end
#   end
#
#   result = MyService.call(params)
#   if result.success?
#     # Handle success
#     result.data[:user]
#   else
#     # Handle failure
#     result.error
#   end
class BaseService
  # Allow calling service as class method: MyService.call(params)
  def self.call(*args, **kwargs, &block)
    new(*args, **kwargs).call(&block)
  end

  # Subclasses must implement this method
  def call
    raise NotImplementedError, "#{self.class} must implement #call"
  end

  private

  # Return a successful result
  def success(data: {}, message: nil)
    Result.new(success: true, data: data, message: message)
  end

  # Return a failed result
  def failure(error:, data: {})
    Result.new(success: false, error: error, data: data)
  end

  # Result object to standardize service responses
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
  end
end
