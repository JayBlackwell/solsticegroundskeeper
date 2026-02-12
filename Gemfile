source "https://rubygems.org"

gem "rails", "~> 7.1.3"
gem "sprockets-rails"
gem "pg", "~> 1.5"
gem "puma", ">= 5.0"
gem "jsbundling-rails"
gem "turbo-rails", "~> 1.5"
gem "stimulus-rails", "~> 1.3"
gem "cssbundling-rails", "~> 1.3"
gem "jbuilder"

# Redis & Background Jobs (commented out temporarily due to Ruby 3.3.0 compatibility)
# gem "redis", "~> 5.0"
# gem "sidekiq", "~> 7.0"
# gem "sidekiq-scheduler", "~> 5.0"

# Authentication & Authorization
gem "devise", "~> 4.9"
gem "pundit", "~> 2.3"

# UI Components
gem "view_component", "~> 3.9"

# File Uploads
gem "aws-sdk-s3", "~> 1.140"
gem "image_processing", "~> 1.12"

# API & Serialization
gem "active_model_serializers", "~> 0.10"
gem "pagy", "~> 43.2"

# PDF Generation
gem "wicked_pdf", "~> 2.7"
gem "wkhtmltopdf-binary", "~> 0.12"

# Excel/CSV
gem "caxlsx", "~> 3.4"
gem "caxlsx_rails", "~> 0.6"

gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false

group :development, :test do
  gem "rspec-rails", "~> 6.1"
  gem "factory_bot_rails", "~> 6.4"
  gem "faker", "~> 3.2"
  gem "pry-rails", "~> 0.3"
  gem "rubocop", "~> 1.59", require: false
  gem "rubocop-rails", "~> 2.23", require: false
  gem "rubocop-rspec", "~> 2.25", require: false
  gem "brakeman", require: false
end

group :development do
  gem "web-console"
end

group :test do
  gem "capybara", "~> 3.39"
  gem "selenium-webdriver", "~> 4.16"
  gem "simplecov", "~> 0.22", require: false
end

gem "rubocop-rails-omakase", "~> 1.1", group: :development
