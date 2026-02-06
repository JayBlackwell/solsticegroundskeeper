# frozen_string_literal: true

# Performance Monitoring Configuration

# Log slow queries in development
if Rails.env.development?
  ActiveSupport::Notifications.subscribe("sql.active_record") do |_name, start, finish, _id, payload|
    duration = (finish - start) * 1000
    if duration > 100 # Log queries slower than 100ms
      Rails.logger.warn "SLOW QUERY (#{duration.round(2)}ms): #{payload[:sql]}"
    end
  end
end

# Production performance monitoring (uncomment when deploying)
# if Rails.env.production?
#   # New Relic
#   # Requires newrelic_rpm gem
#   # Configuration in config/newrelic.yml
#
#   # AppSignal
#   # Requires appsignal gem
#   # Appsignal.config = Appsignal::Config.new(
#   #   Dir.pwd,
#   #   Rails.env,
#   #   name: "Solstice Groundskeeper",
#   #   push_api_key: ENV['APPSIGNAL_PUSH_API_KEY']
#   # )
#
#   # Skylight
#   # Requires skylight gem
#   # Configuration in config/skylight.yml
# end

# Request timeout configuration
Rails.application.config.to_prepare do
  # Timeout for requests (30 seconds default)
  Rack::Timeout.timeout = ENV.fetch("RACK_TIMEOUT", 30).to_i if defined?(Rack::Timeout)
end
