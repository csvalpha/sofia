source 'https://rubygems.org'

gem 'active_model_otp', '~> 2.3', '>= 2.3.4'
gem 'bcrypt', '~> 3.1.22'
gem 'bootsnap', '~> 1.26.0'
gem 'browser', '~> 6.2.0'
# Rails 7.2 passes a positional options hash to ConnectionPool.new (RedisCacheStore); connection_pool 3 is keyword-only.
# Drop this pin once Rails calls ConnectionPool.new(**pool_options).
gem 'connection_pool', '< 4'
# csv is no longer a default gem from Ruby 3.4 onwards, used for importing users
gem 'cssbundling-rails', '~> 1.4', '>= 1.4.3'
gem 'csv', '~> 3.3'
gem 'dartsass-rails', '~> 0.5.1'
gem 'devise', '~>5.0.4'
gem 'devise-i18n', '~>1.16.0'
gem 'factory_bot_rails', '~> 6.5.1'
gem 'faker', '~> 3.8.0'
gem 'grover', '~> 2.0.1'
gem 'http', '~> 6.0.4'
gem 'jbuilder', '~> 2.15.1'
gem 'jsbundling-rails', '~> 1.3', '>= 1.3.1'
gem 'kaminari', '~> 1.2.2'
gem 'mollie-api-ruby', '~> 4.19.0'
gem 'net-imap', '~> 0.6.7'
gem 'net-pop',  '~> 0.1.2'
gem 'net-smtp', '~> 0.5.1'
gem 'omniauth', '~> 2.2.0'
gem 'omniauth-identity', '~> 3.2', '>= 3.2.1'
gem 'omniauth-oauth2', '~> 1.9.0'
gem 'paper_trail', '~> 17.0.0'
gem 'paranoia', '~> 3.1.0'
gem 'pg', '~> 1.6.3'
gem 'puma', '~> 8.1.3'
gem 'pundit', '~> 2.5.2'
gem 'rack-attack', '~> 6.8.0'
gem 'rails', '~> 7.2.3', '>= 7.2.3.2'
gem 'rails-i18n', '~> 7.0.10'
gem 'redis', '~> 5.4', '>= 5.4.1'
gem 'rest-client', '~> 2.1.0'
gem 'rqrcode', '~> 3.2'
gem 'sentry-rails', '~> 7.3'
gem 'sentry-ruby', '~> 7.3'
gem 'sentry-sidekiq', '~> 7.3'
gem 'sidekiq', '~> 8.0.10'
gem 'sidekiq-scheduler', '~> 6.0.2'
gem 'simple_form', '~> 5.4.1'
gem 'sprockets-rails', '~> 3.5', '>= 3.5.2'
gem 'turbo-rails', '~> 2.0', '>= 2.0.23'
gem 'uglifier', '~> 4.2.1'
gem 'validates_timeliness', '~> 7.1.0'

group :development, :test do
  gem 'awesome_print', '~> 1.9.2'
  gem 'better_errors', '~> 2.10.1'
  gem 'brakeman', '~> 8.0.6', require: false
  gem 'bullet', '~> 8.2'
  gem 'colorize', '~> 1.1.0'
  gem 'database_consistency', '~> 3.0.12'
  gem 'dotenv-rails', '~> 3.2.0'
  gem 'guard-livereload', '~> 2.5.2'
  gem 'guard-rspec', '~> 4.7.3', require: false
  gem 'pry-byebug', '~> 3.12.0'
  gem 'pry-rails', '~> 0.3.11'
  gem 'rb-readline', '~> 0.5.5'
  gem 'rspec-rails', '~> 8.0.4'
end

group :development do
  gem 'capistrano-sidekiq', '~> 3.2.0'
  gem 'foreman', '~> 0.90.0', require: false
  gem 'listen', '~> 3.10.0'
  gem 'mina', '~> 1.2.5'
  gem 'spring', '~> 4.7.0', require: false
  gem 'spring-commands-rspec', '~> 1.0.4', require: false
  gem 'spring-watcher-listen', '~> 2.1.0', require: false
  gem 'web-console', '~> 4.2.1'
end

group :test do
  gem 'rails-controller-testing', '~> 1.0.5'
  gem 'rubocop', '~> 1.91.0', require: false
  gem 'rubocop-factory_bot', '~> 2.28.0', require: false
  gem 'rubocop-performance', '~> 1.27', require: false
  gem 'rubocop-rails', '~> 2.37', require: false
  gem 'rubocop-rspec', '~> 3.10', '>= 3.10.2', require: false
  gem 'rubocop-rspec_rails', '~> 2.32', require: false
  gem 'simplecov', '~> 1.3.2', require: false
  gem 'simplecov-lcov', '~> 0.9.0', require: false
  gem 'terminal-notifier-guard', '~> 1.7.0'
  gem 'timecop', '~> 0.9.11'
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[mingw mswin x64_mingw jruby]
