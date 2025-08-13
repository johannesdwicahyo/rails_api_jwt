# Rails API JWT Template
# A comprehensive Rails API template with JWT authentication, advanced filtering, and modern development tools
#
# Usage:
#   rails new myapp --api -m template.rb
#   rails new myapp --api -m https://raw.githubusercontent.com/yourusername/yourrepo/main/template.rb

def ask_question(question, default = nil)
  answer = ask(question)
  answer.present? ? answer : default
end

def rails_version
  @rails_version ||= Gem::Version.new(Rails::VERSION::STRING)
end

def rails_8?
  Gem::Requirement.new(">= 8.0.0").satisfied_by? rails_version
end

def add_gems
  say "Adding gems to Gemfile...", :green
  
  # Remove default gems that will be replaced
  gsub_file "Gemfile", /gem 'sqlite3'.*\n/, ""
  
  # Core Rails API gems
  gem "pg", "~> 1.1"
  gem "puma", ">= 5.0"
  gem "bootsnap", require: false
  gem "tzinfo-data", platforms: %i[ windows jruby ]
  
  # Authentication and Authorization
  gem "devise"
  gem "devise-jwt"
  gem "cancancan"
  gem "jwt"
  
  # Admin Panel
  gem "activeadmin"
  gem "activeadmin_assets", "~> 1.2"
  gem "sprockets-rails"
  gem "sassc-rails"
  
  # Pagination
  gem "pagy"
  
  # Search and Filtering
  gem "ransack"
  
  # JSON API Serialization
  gem "jsonapi-serializer"
  
  # Validation
  gem "dry-validation"
  gem "dry-schema"
  gem "dry-types"
  gem "dry-monads"
  
  # Background Jobs
  gem "sidekiq"
  
  # UUIDv7 Support
  gem "uuid7"
  
  # Use Rack CORS for handling Cross-Origin Resource Sharing (CORS)
  gem "rack-cors"
  
  # Rate Limiting
  gem "rack-attack"
  
  # API Documentation
  gem "rswag"
  gem "rswag-api"
  gem "rswag-ui"
  
  # Caching
  gem "redis", ">= 4.0"
  
  # Structured Logging
  gem "lograge"
  
  if rails_8?
    gem "solid_cache"
    gem "solid_queue"
    gem "solid_cable"
    gem "kamal", require: false
    gem "thruster", require: false
  end
  
  # Development and Test gems
  gem_group :development, :test do
    gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
    gem "rspec-rails"
    gem "factory_bot_rails"
    gem "faker"
    gem "shoulda-matchers"
    gem "database_cleaner-active_record"
    gem "rspec-json_expectations"
    gem "webmock"
    gem "vcr"
    gem "rswag-specs"
    gem "brakeman", require: false
    gem "rubocop", require: false
    gem "rubocop-rails", require: false
    gem "rubocop-rspec", require: false
    gem "rubocop-performance", require: false
  end
  
  gem_group :test do
    gem "simplecov", require: false
    gem "timecop"
  end
  
  gem_group :development do
    gem "listen"
    gem "annotate"
    gem "bullet"
  end
end

def setup_database
  say "Setting up database configuration...", :green
  
  app_name = Rails.application.class.module_parent_name.underscore
  
  template_content = <<~YML
    default: &default
      adapter: postgresql
      encoding: unicode
      pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>
      username: <%= ENV.fetch("DATABASE_USERNAME") { "postgres" } %>
      password: <%= ENV.fetch("DATABASE_PASSWORD") { "postgres" } %>
      host: <%= ENV.fetch("DATABASE_HOST") { "localhost" } %>
      port: <%= ENV.fetch("DATABASE_PORT") { 5432 } %>

    development:
      <<: *default
      database: #{app_name}_development

    test:
      <<: *default
      database: #{app_name}_test

    production:
      <<: *default
      database: #{app_name}_production
      username: <%= ENV.fetch("DATABASE_USERNAME") %>
      password: <%= ENV.fetch("DATABASE_PASSWORD") %>
      host: <%= ENV.fetch("DATABASE_HOST") %>
      port: <%= ENV.fetch("DATABASE_PORT") %>
  YML
  
  create_file "config/database.yml", template_content, force: true
end

def setup_application_config
  say "Configuring application...", :green
  
  application_config = <<~RUBY
    require_relative "boot"

    require "rails"
    require "active_model/railtie"
    require "active_job/railtie"
    require "active_record/railtie"
    require "action_controller/railtie"
    require "action_mailer/railtie"
    require "action_view/railtie"
    require "action_cable/railtie"

    Bundler.require(*Rails.groups)

    module #{Rails.application.class.module_parent_name}
      class Application < Rails::Application
        config.load_defaults #{Rails::VERSION::MAJOR}.#{Rails::VERSION::MINOR}
        config.autoload_lib(ignore: %w(assets tasks))

        # Configuration for the application, engines, and railties goes here.
        config.api_only = true

        # Middleware
        config.middleware.use ActionDispatch::Cookies
        config.middleware.use ActionDispatch::Session::CookieStore

        # Background Jobs
        config.active_job.queue_adapter = :sidekiq

        # Time Zone
        config.time_zone = 'UTC'

        # UUID as primary key
        config.generators do |g|
          g.orm :active_record, primary_key_type: :uuid
        end

        # Exception handling
        config.exceptions_app = self.routes
      end
    end
  RUBY
  
  create_file "config/application.rb", application_config, force: true
end

def setup_routes
  say "Setting up routes...", :green
  
  routes_content = <<~RUBY
    Rails.application.routes.draw do
      # API Documentation
      mount Rswag::Ui::Engine => '/api-docs'
      mount Rswag::Api::Engine => '/api-docs'
      
      # Admin Panel
      devise_for :admin_users, ActiveAdmin::Devise.config
      ActiveAdmin.routes(self)
      
      # Health Check
      get "up" => "rails/health#show", as: :rails_health_check
      
      # API Routes
      namespace :api do
        namespace :v1 do
          # Authentication
          devise_for :users, path: '', path_names: {
            sign_in: 'login',
            sign_out: 'logout',
            registration: 'signup'
          }, controllers: {
            sessions: 'api/v1/sessions',
            registrations: 'api/v1/registrations'
          }
          
          # Protected routes
          authenticate :user do
            resources :users, only: [:index, :show, :update]
            # Add your API resources here
            # resources :tasks
            # resources :articles
          end
        end
      end
      
      # Sidekiq Web Interface (for development)
      if Rails.env.development?
        require 'sidekiq/web'
        mount Sidekiq::Web => '/sidekiq'
      end
    end
  RUBY
  
  create_file "config/routes.rb", routes_content, force: true
end

def create_searchable_concern
  say "Creating Searchable concern...", :green
  
  searchable_content = <<~RUBY
    # frozen_string_literal: true

    # Searchable concern for API controllers
    # Provides search, filter, sort, and pagination functionality with customizable options
    module Searchable
      extend ActiveSupport::Concern

      included do
        before_action :set_search_params, only: [:index]
        before_action :validate_search_params, only: [:index]
      end

      module ClassMethods
        # Configure searchable options for the controller
        def searchable_by(options = {})
          @searchable_config = {
            search_fields: options[:search_fields] || [],
            filter_fields: options[:filter_fields] || {},
            sort_fields: options[:sort_fields] || [],
            default_sort: options[:default_sort] || { created_at: :desc },
            search_method: options[:search_method] || :ilike,
            per_page: options[:per_page] || 20,
            max_per_page: options[:max_per_page] || 100,
            allowed_operators: options[:allowed_operators] || [:eq, :not_eq, :gt, :gte, :lt, :lte, :in, :not_in, :like, :ilike]
          }
        end

        def searchable_config
          @searchable_config ||= {
            search_fields: [],
            filter_fields: {},
            sort_fields: [],
            default_sort: { created_at: :desc },
            search_method: :ilike,
            per_page: 20,
            max_per_page: 100,
            allowed_operators: [:eq, :not_eq, :gt, :gte, :lt, :lte, :in, :not_in, :like, :ilike]
          }
        end
      end

      private

      def set_search_params
        @search_params = {
          q: params[:q] || '',
          filters: parse_filters(params[:filters] || {}),
          sort: parse_sort(params[:sort]),
          page: [params[:page].to_i, 1].max,
          per_page: validate_per_page(params[:per_page])
        }
      end

      def validate_search_params
        # Add validation logic here
      end

      # Main method to apply search, filter, sort to a collection
      def apply_search(collection)
        result = collection

        # Apply search
        result = apply_text_search(result) if @search_params[:q].present?

        # Apply filters
        result = apply_filters(result) if @search_params[:filters].any?

        # Apply sorting
        result = apply_sorting(result)

        # Apply pagination
        paginated_result = apply_pagination(result)
        
        [@pagy, paginated_result]
      end

      def apply_text_search(collection)
        return collection if @search_params[:q].blank?

        search_fields = searchable_config[:search_fields]
        return collection if search_fields.empty?

        search_query = @search_params[:q].strip
        search_term = "%\#{search_query.downcase}%"
        
        conditions = search_fields.map do |field|
          "\#{collection.table_name}.\#{field} ILIKE ?"
        end

        where_clause = conditions.join(' OR ')
        values = Array.new(search_fields.size, search_term)

        collection.where(where_clause, *values)
      end

      def apply_filters(collection)
        @search_params[:filters].each do |field, filter_data|
          next unless valid_filter_field?(field)

          operator = filter_data[:operator]&.to_sym || :eq
          value = filter_data[:value]

          collection = apply_single_filter(collection, field, operator, value)
        end

        collection
      end

      def apply_single_filter(collection, field, operator, value)
        field_name = "\#{collection.table_name}.\#{field}"

        case operator
        when :eq
          collection.where(field_name => value)
        when :not_eq
          collection.where.not(field_name => value)
        when :gt
          collection.where("\#{field_name} > ?", value)
        when :gte
          collection.where("\#{field_name} >= ?", value)
        when :lt
          collection.where("\#{field_name} < ?", value)
        when :lte
          collection.where("\#{field_name} <= ?", value)
        when :in
          values = value.is_a?(Array) ? value : value.to_s.split(',')
          collection.where(field_name => values)
        when :not_in
          values = value.is_a?(Array) ? value : value.to_s.split(',')
          collection.where.not(field_name => values)
        when :like, :ilike
          collection.where("\#{field_name} ILIKE ?", "%\#{value}%")
        else
          collection
        end
      rescue => e
        Rails.logger.warn "Filter error for \#{field} with operator \#{operator}: \#{e.message}"
        collection
      end

      def apply_sorting(collection)
        sort_params = @search_params[:sort]
        return collection.order(searchable_config[:default_sort]) if sort_params.empty?

        order_hash = {}
        sort_params.each do |field, direction|
          next unless valid_sort_field?(field)
          order_hash[field] = direction
        end

        collection.order(order_hash)
      end

      def apply_pagination(collection)
        page = @search_params[:page]
        per_page = @search_params[:per_page]

        @pagy, paginated_collection = pagy(collection, page: page, limit: per_page)
        
        paginated_collection
      end

      def parse_filters(filters_param)
        return {} unless filters_param.is_a?(Hash)

        parsed_filters = {}
        filters_param.each do |field, filter_value|
          if filter_value.is_a?(Hash)
            parsed_filters[field] = {
              operator: filter_value[:operator] || filter_value['operator'],
              value: filter_value[:value] || filter_value['value']
            }
          else
            parsed_filters[field] = {
              operator: :eq,
              value: filter_value
            }
          end
        end

        parsed_filters
      end

      def parse_sort(sort_param)
        return {} if sort_param.blank?

        sort_hash = {}
        
        if sort_param.is_a?(Hash)
          sort_param.each do |field, direction|
            sort_hash[field.to_s] = parse_sort_direction(direction)
          end
        elsif sort_param.is_a?(String)
          sort_param.split(',').each do |sort_item|
            if sort_item.include?(':')
              field, direction = sort_item.split(':')
              sort_hash[field.strip] = parse_sort_direction(direction)
            elsif sort_item.start_with?('-')
              field = sort_item[1..-1]
              sort_hash[field] = :desc
            else
              sort_hash[sort_item.strip] = :asc
            end
          end
        end

        sort_hash
      end

      def parse_sort_direction(direction)
        case direction.to_s.downcase
        when 'desc', 'descending', '-1'
          :desc
        else
          :asc
        end
      end

      def validate_per_page(per_page_param)
        per_page = per_page_param.to_i
        max_per_page = searchable_config[:max_per_page]
        default_per_page = searchable_config[:per_page]

        return default_per_page if per_page <= 0
        return max_per_page if per_page > max_per_page
        
        per_page
      end

      def valid_filter_field?(field)
        searchable_config[:filter_fields].keys.include?(field.to_sym)
      end

      def valid_sort_field?(field)
        searchable_config[:sort_fields].include?(field.to_sym)
      end

      def searchable_config
        self.class.searchable_config
      end
    end
  RUBY
  
  create_file "app/controllers/concerns/searchable.rb", searchable_content
end

def setup_models
  say "Setting up base models...", :green
  
  # Application Record
  application_record_content = <<~RUBY
    class ApplicationRecord < ActiveRecord::Base
      primary_abstract_class

      # UUID as primary key for all models
      self.implicit_order_column = "created_at"

      # Shared scopes
      scope :recent, -> { order(created_at: :desc) }
      scope :oldest, -> { order(created_at: :asc) }
    end
  RUBY
  
  create_file "app/models/application_record.rb", application_record_content, force: true
  
  # User model
  user_model_content = <<~RUBY
    class User < ApplicationRecord
      # Devise modules
      devise :database_authenticatable, :registerable,
             :recoverable, :rememberable, :validatable,
             :jwt_authenticatable, jwt_revocation_strategy: Devise::JWT::RevocationStrategies::Null

      # Enums
      enum role: { user: 0, moderator: 1, admin: 2 }, _default: :user

      # Validations
      validates :email, presence: true, uniqueness: true
      validates :role, presence: true

      # Callbacks
      before_create :set_default_role

      private

      def set_default_role
        self.role ||= :user
      end

      def jwt_subject
        id
      end
    end
  RUBY
  
  create_file "app/models/user.rb", user_model_content, force: true
  
  # Ability model for CanCanCan
  ability_model_content = <<~RUBY
    class Ability
      include CanCan::Ability

      def initialize(user)
        user ||= User.new # Guest user (not logged in)

        if user.admin?
          can :manage, :all
        elsif user.moderator?
          can :read, :all
          can :manage, User, id: user.id
        else
          # Regular user permissions
          can :read, User, id: user.id
          can :update, User, id: user.id
        end
      end
    end
  RUBY
  
  create_file "app/models/ability.rb", ability_model_content, force: true
end

def setup_controllers
  say "Setting up base controllers...", :green
  
  # Application Controller
  application_controller_content = <<~RUBY
    class ApplicationController < ActionController::API
      include CanCan::ControllerAdditions
      
      before_action :authenticate_user!, except: [:health]
      before_action :configure_permitted_parameters, if: :devise_controller?

      # Error handling
      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
      rescue_from CanCan::AccessDenied, with: :access_denied
      rescue_from ActionController::ParameterMissing, with: :parameter_missing

      private

      def record_not_found(exception)
        render json: {
          errors: [{
            status: '404',
            title: 'Record Not Found',
            detail: exception.message
          }]
        }, status: :not_found
      end

      def access_denied(exception)
        render json: {
          errors: [{
            status: '403',
            title: 'Access Denied',
            detail: exception.message
          }]
        }, status: :forbidden
      end

      def parameter_missing(exception)
        render json: {
          errors: [{
            status: '400',
            title: 'Parameter Missing',
            detail: exception.message
          }]
        }, status: :bad_request
      end

      def configure_permitted_parameters
        devise_parameter_sanitizer.permit(:sign_up, keys: [:email, :password, :password_confirmation])
        devise_parameter_sanitizer.permit(:account_update, keys: [:email, :password, :password_confirmation, :current_password])
      end
    end
  RUBY
  
  create_file "app/controllers/application_controller.rb", application_controller_content, force: true
  
  # API Base Controller
  directory "app/controllers/api/v1"
  api_base_controller_content = <<~RUBY
    class Api::V1::BaseController < ApplicationController
      include Searchable
      include Pagy::Backend

      before_action :authenticate_user!

      private

      def pagy_metadata(pagy)
        {
          current_page: pagy.page,
          per_page: pagy.limit,
          total_pages: pagy.pages,
          total_count: pagy.count,
          next_page: pagy.next,
          prev_page: pagy.prev
        }
      end
    end
  RUBY
  
  create_file "app/controllers/api/v1/base_controller.rb", api_base_controller_content, force: true
  
  # Sessions Controller
  sessions_controller_content = <<~RUBY
    class Api::V1::SessionsController < Devise::SessionsController
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        render json: {
          data: {
            user: {
              id: resource.id,
              email: resource.email,
              role: resource.role
            }
          },
          message: 'Logged in successfully'
        }, status: :ok
      end

      def respond_to_on_destroy
        if current_user
          render json: {
            message: 'Logged out successfully'
          }, status: :ok
        else
          render json: {
            message: 'Could not log out'
          }, status: :unauthorized
        end
      end
    end
  RUBY
  
  create_file "app/controllers/api/v1/sessions_controller.rb", sessions_controller_content, force: true
  
  # Registrations Controller
  registrations_controller_content = <<~RUBY
    class Api::V1::RegistrationsController < Devise::RegistrationsController
      respond_to :json

      private

      def respond_with(resource, _opts = {})
        if resource.persisted?
          render json: {
            data: {
              user: {
                id: resource.id,
                email: resource.email,
                role: resource.role
              }
            },
            message: 'Signed up successfully'
          }, status: :created
        else
          render json: {
            errors: resource.errors.full_messages
          }, status: :unprocessable_entity
        end
      end
    end
  RUBY
  
  create_file "app/controllers/api/v1/registrations_controller.rb", registrations_controller_content, force: true
end

def setup_initializers
  say "Setting up initializers...", :green
  
  # CORS
  cors_content = <<~RUBY
    Rails.application.config.middleware.insert_before 0, Rack::Cors do
      allow do
        origins '*'
        resource '*',
          headers: :any,
          methods: [:get, :post, :put, :patch, :delete, :options, :head],
          expose: ['Authorization']
      end
    end
  RUBY
  
  create_file "config/initializers/cors.rb", cors_content, force: true
  
  # Devise JWT
  devise_jwt_content = <<~RUBY
    Devise.setup do |config|
      config.jwt do |jwt|
        jwt.secret = Rails.application.credentials.jwt_secret_key || Rails.application.secret_key_base
        jwt.dispatch_requests = [
          ['POST', %r{^/api/v1/login$}]
        ]
        jwt.revocation_requests = [
          ['DELETE', %r{^/api/v1/logout$}]
        ]
        jwt.expiration_time = 1.day.to_i
      end
    end
  RUBY
  
  create_file "config/initializers/devise_jwt.rb", devise_jwt_content
  
  # Pagy
  pagy_content = <<~RUBY
    require 'pagy/extras/metadata'
    require 'pagy/extras/overflow'

    Pagy::DEFAULT[:limit] = 20
    Pagy::DEFAULT[:overflow] = :last_page
  RUBY
  
  create_file "config/initializers/pagy.rb", pagy_content
  
  # UUID
  uuid_content = <<~RUBY
    Rails.application.config.generators do |g|
      g.orm :active_record, primary_key_type: :uuid
    end
  RUBY
  
  create_file "config/initializers/uuid.rb", uuid_content
end

def setup_migrations
  say "Setting up database migrations...", :green
  
  # Create initial migration for UUID extension
  generate "migration", "EnableUuidExtension"
  
  uuid_migration_content = <<~RUBY
    class EnableUuidExtension < ActiveRecord::Migration[#{Rails::VERSION::MAJOR}.#{Rails::VERSION::MINOR}]
      def change
        enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')
        enable_extension 'uuid-ossp' unless extension_enabled?('uuid-ossp')
      end
    end
  RUBY
  
  migration_file = Dir.glob("db/migrate/*_enable_uuid_extension.rb").first
  create_file migration_file, uuid_migration_content, force: true if migration_file
  
  # Generate Devise configuration
  generate "devise:install"
  generate "devise", "User"
  
  # Update User migration to use UUID
  sleep 1 # Ensure different timestamp
  user_migration_content = <<~RUBY
    class DeviseCreateUsers < ActiveRecord::Migration[#{Rails::VERSION::MAJOR}.#{Rails::VERSION::MINOR}]
      def change
        create_table :users, id: :uuid do |t|
          t.string :email,              null: false, default: ""
          t.string :encrypted_password, null: false, default: ""
          t.integer :role, default: 0, null: false
          
          t.string   :reset_password_token
          t.datetime :reset_password_sent_at
          t.datetime :remember_created_at

          t.timestamps null: false
        end

        add_index :users, :email,                unique: true
        add_index :users, :reset_password_token, unique: true
        add_index :users, :role
      end
    end
  RUBY
  
  user_migration_file = Dir.glob("db/migrate/*_devise_create_users.rb").first
  create_file user_migration_file, user_migration_content, force: true if user_migration_file
end

def setup_rspec
  say "Setting up RSpec...", :green
  
  # Generate RSpec
  generate "rspec:install"
  
  spec_helper_content = <<~RUBY
    require 'simplecov'
    SimpleCov.start 'rails' do
      add_filter '/spec/'
      add_filter '/config/'
      add_filter '/vendor/'
    end

    require 'webmock/rspec'
    require 'vcr'

    VCR.configure do |config|
      config.cassette_library_dir = 'spec/vcr_cassettes'
      config.hook_into :webmock
      config.configure_rspec_metadata!
    end

    RSpec.configure do |config|
      config.expect_with :rspec do |expectations|
        expectations.include_chain_clauses_in_custom_matcher_descriptions = true
      end

      config.mock_with :rspec do |mocks|
        mocks.verify_partial_doubles = true
      end

      config.shared_context_metadata_behavior = :apply_to_host_groups
      config.filter_run_when_matching :focus
      config.disable_monkey_patching!
      config.warnings = true
      config.default_formatter = "doc" if config.files_to_run.one?
      config.order = :random
      Kernel.srand config.seed
    end
  RUBY
  
  create_file "spec/spec_helper.rb", spec_helper_content, force: true
  
  rails_helper_content = <<~RUBY
    require 'spec_helper'
    ENV['RAILS_ENV'] ||= 'test'
    require File.expand_path('../config/environment', __dir__)
    abort("The Rails environment is running in production mode!") if Rails.env.production?
    require 'rspec/rails'
    require 'factory_bot_rails'
    require 'shoulda/matchers'
    require 'database_cleaner/active_record'

    begin
      ActiveRecord::Migration.maintain_test_schema!
    rescue ActiveRecord::PendingMigrationError => e
      puts e.to_s.strip
      exit 1
    end

    RSpec.configure do |config|
      config.fixture_path = "\#{::Rails.root}/spec/fixtures"
      config.use_transactional_fixtures = false
      config.infer_spec_type_from_file_location!
      config.filter_rails_from_backtrace!

      # FactoryBot
      config.include FactoryBot::Syntax::Methods

      # Shoulda Matchers
      config.include(Shoulda::Matchers::ActiveModel, type: :model)
      config.include(Shoulda::Matchers::ActiveRecord, type: :model)

      # Database Cleaner
      config.before(:suite) do
        DatabaseCleaner.strategy = :transaction
        DatabaseCleaner.clean_with(:truncation)
      end

      config.around(:each) do |example|
        DatabaseCleaner.cleaning do
          example.run
        end
      end

      # Devise helpers
      config.include Devise::Test::IntegrationHelpers, type: :request
    end

    Shoulda::Matchers.configure do |config|
      config.integrate do |with|
        with.test_framework :rspec
        with.library :rails
      end
    end
  RUBY
  
  create_file "spec/rails_helper.rb", rails_helper_content, force: true
end

def setup_documentation
  say "Setting up documentation...", :green
  
  readme_content = <<~MD
    # #{Rails.application.class.module_parent_name}

    A comprehensive Rails API with JWT authentication, advanced filtering, and modern development tools.

    ## Features

    - **JWT Authentication** with Devise
    - **Role-based Authorization** with CanCanCan
    - **Advanced Filtering** with custom Searchable concern
    - **Pagination** with Pagy
    - **API Documentation** with Rswag/Swagger
    - **Background Jobs** with Sidekiq
    - **Comprehensive Testing** with RSpec
    - **Code Quality** with RuboCop
    - **UUIDv7** primary keys for all models

    ## Getting Started

    ### Prerequisites

    - Ruby #{RUBY_VERSION}
    - Rails #{Rails::VERSION::STRING}
    - PostgreSQL 12+
    - Redis 6+

    ### Installation

    1. Install dependencies
    ```bash
    bundle install
    ```

    2. Setup database
    ```bash
    rails db:create
    rails db:migrate
    ```

    3. Start the server
    ```bash
    rails server
    ```

    4. Start Sidekiq (in another terminal)
    ```bash
    bundle exec sidekiq
    ```

    ## API Documentation

    Visit `/api-docs` for interactive API documentation powered by Swagger UI.

    ## Authentication

    ### Register
    ```bash
    POST /api/v1/signup
    {
      "user": {
        "email": "user@example.com",
        "password": "password123",
        "password_confirmation": "password123"
      }
    }
    ```

    ### Login
    ```bash
    POST /api/v1/login
    {
      "user": {
        "email": "user@example.com",
        "password": "password123"
      }
    }
    ```

    ### Use JWT Token
    ```bash
    Authorization: Bearer <jwt_token>
    ```

    ## Advanced Filtering

    All API endpoints support advanced filtering:

    ```bash
    # Search
    GET /api/v1/resources?q=search_term

    # Filter
    GET /api/v1/resources?filters[status]=active&filters[priority]=high

    # Sort
    GET /api/v1/resources?sort=created_at:desc

    # Pagination
    GET /api/v1/resources?page=2&per_page=25
    ```

    ## Testing

    Run the full test suite:
    ```bash
    bundle exec rspec
    ```

    ## License

    This project is licensed under the MIT License.
  MD
  
  create_file "README.md", readme_content, force: true
end

def setup_docker
  say "Setting up Docker configuration...", :green
  
  dockerfile_content = <<~DOCKERFILE
    FROM ruby:#{RUBY_VERSION}-alpine

    RUN apk add --no-cache \\
      build-base \\
      postgresql-dev \\
      git \\
      bash \\
      tzdata

    WORKDIR /app

    COPY Gemfile Gemfile.lock ./
    RUN bundle install

    COPY . .

    EXPOSE 3000

    CMD ["rails", "server", "-b", "0.0.0.0"]
  DOCKERFILE
  
  create_file "Dockerfile", dockerfile_content, force: true
  
  docker_compose_content = <<~YAML
    version: '3.8'

    services:
      db:
        image: postgres:15
        environment:
          POSTGRES_PASSWORD: postgres
          POSTGRES_DB: #{Rails.application.class.module_parent_name.underscore}_development
        ports:
          - "5432:5432"
        volumes:
          - postgres_data:/var/lib/postgresql/data

      redis:
        image: redis:7
        ports:
          - "6379:6379"

      web:
        build: .
        ports:
          - "3000:3000"
        volumes:
          - .:/app
        environment:
          DATABASE_HOST: db
          REDIS_URL: redis://redis:6379/1
        depends_on:
          - db
          - redis

      sidekiq:
        build: .
        command: bundle exec sidekiq
        volumes:
          - .:/app
        environment:
          DATABASE_HOST: db
          REDIS_URL: redis://redis:6379/1
        depends_on:
          - db
          - redis

    volumes:
      postgres_data:
  YAML
  
  create_file "docker-compose.yml", docker_compose_content, force: true
end

def final_setup
  say "Running final setup...", :green
  
  # Bundle install
  Bundler.with_unbundled_env do
    run "bundle install"
  end
  
  # Setup database
  rails_command "db:create"
  rails_command "db:migrate"
  
  # Generate ActiveAdmin
  generate "active_admin:install"
  
  # Generate Rswag
  generate "rswag:install"
  
  # Initialize git repository
  git :init
  git add: "."
  git commit: %Q{ -m "Initial commit with Rails API JWT template" }
  
  say "🎉 Rails API JWT template setup complete!", :green
  say "💡 Next steps:", :blue
  say "   1. Start the Rails server: rails server"
  say "   2. Start Sidekiq: bundle exec sidekiq"
  say "   3. Visit /api-docs for API documentation"
  say "   4. Test authentication endpoints at /api/v1/signup and /api/v1/login"
  say "   5. Add your custom models and controllers"
end

# Template execution starts here
say "🚀 Setting up Rails API with JWT Authentication...", :green

add_gems

after_bundle do
  setup_database
  setup_application_config
  setup_routes
  create_searchable_concern
  setup_models
  setup_controllers
  setup_initializers
  setup_migrations
  setup_rspec
  setup_documentation
  setup_docker
  final_setup
end

say "✅ Template applied successfully!", :green
