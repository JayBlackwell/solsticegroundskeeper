# frozen_string_literal: true

# Error Tracking Configuration
# Uncomment and configure when deploying to production

# Option 1: Sentry (Recommended)
# if Rails.env.production?
#   Sentry.init do |config|
#     config.dsn = ENV['SENTRY_DSN']
#     config.breadcrumbs_logger = [:active_support_logger, :http_logger]
#     config.traces_sample_rate = 0.25
#     config.profiles_sample_rate = 0.25
#   end
# end

# Option 2: Honeybadger
# if Rails.env.production?
#   Honeybadger.configure do |config|
#     config.api_key = ENV['HONEYBADGER_API_KEY']
#     config.env = Rails.env
#   end
# end

# Option 3: Rollbar
# if Rails.env.production?
#   Rollbar.configure do |config|
#     config.access_token = ENV['ROLLBAR_ACCESS_TOKEN']
#     config.environment = Rails.env
#   end
# end

# Custom error notification (fallback)
if Rails.env.production?
  Rails.application.config.middleware.use ExceptionNotification::Rack,
    email: {
      deliver_with: :deliver_later,
      email_prefix: "[Solstice Groundskeeper ERROR] ",
      sender_address: ENV.fetch("ERROR_EMAIL_SENDER", "errors@solsticegrounds.com"),
      exception_recipients: ENV.fetch("ERROR_EMAIL_RECIPIENTS", "admin@solsticegrounds.com").split(",")
    }
end
