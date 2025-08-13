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

def add_template_repository_to_source_path
  if __FILE__ =~ %r{\Ahttps?://}
    require "tmpdir"
    source_paths.unshift(tempdir = Dir.mktmpdir("rails-template-"))
    at_exit { FileUtils.remove_entry(tempdir) }
    git clone: [
      "--quiet",
      "https://github.com/yourusername/yourrepo.git",
      tempdir
    ].map(&:shellescape).join(" ")

    if (branch = __FILE__[%r{rails-template/(.+)/template.rb}, 1])
      Dir.chdir(tempdir) { git checkout: branch }
    end
  else
    source_paths.unshift(File.dirname(__FILE__))
  end
end

def rails_version
  @rails_version ||= Gem::Version.new(Rails::VERSION::STRING)
end

def rails_8?
  Gem::Requirement.new(">= 8.0.0").satisfied_by? rails_version
end

def add_gems
  say "Adding gems to Gemfile...", :green
  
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
  gem "activeadmin_assets"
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
  
  # Performance Monitoring
  gem "newrelic_rpm"
  
  # Metrics Collection
  gem "statsd-instrument"
  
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
    gem "json_spec"
    gem "webmock"
    gem "vcr"
    gem "rswag-specs"
    gem "brakeman", require: false
    gem "rubocop", require: false
    gem "rubocop-rails", require: false
    gem "rubocop-rspec", require: false
    gem "rubocop-performance", require: false
    gem "rubocop-capybara", require: false
    gem "reek", require: false
    gem "rails_best_practices", require: false
    gem "yard"
  end
  
  gem_group :test do
    gem "simplecov", require: false
    gem "simplecov-lcov", require: false
    gem "timecop"
  end
  
  gem_group :development do
    gem "listen"
    gem "spring"
    gem "spring-watcher-listen"
    gem "annotate"
    gem "bullet"
    gem "letter_opener"
  end
end

def copy_templates
  say "Setting up template files...", :green
  
  # Copy concern files
  copy_file "app/controllers/concerns/searchable.rb", force: true
  
  # Copy initializers
  copy_file "config/initializers/cors.rb", force: true
  copy_file "config/initializers/devise_jwt.rb"
  copy_file "config/initializers/rack_attack.rb"
  copy_file "config/initializers/pagy.rb"
  copy_file "config/initializers/lograge.rb"
  copy_file "config/initializers/performance_monitoring.rb"
  copy_file "config/initializers/sidekiq.rb"
  copy_file "config/initializers/caching.rb"
  copy_file "config/initializers/statsd.rb"
  copy_file "config/initializers/rswag_ui.rb"
  copy_file "config/initializers/background_jobs.rb"
  copy_file "config/initializers/active_admin.rb"
  copy_file "config/initializers/rswag_api.rb"
  copy_file "config/initializers/bullet.rb"
  copy_file "config/initializers/uuid.rb"
  
  # Copy database configuration
  template "config/database.yml.tt", force: true
  
  # Copy application configuration
  copy_file "config/application.rb", force: true
  copy_file "config/routes.rb", force: true
  
  # Copy base controllers
  copy_file "app/controllers/application_controller.rb", force: true
  copy_file "app/controllers/api/v1/base_controller.rb"
  
  # Copy models
  copy_file "app/models/application_record.rb", force: true
  copy_file "app/models/user.rb"
  copy_file "app/models/ability.rb"
  
  # Copy specs
  directory "spec", force: true
  
  # Copy documentation
  copy_file "docs/API.md"
  copy_file "docs/AUTHENTICATION.md"
  copy_file "docs/DEPLOYMENT.md"
  copy_file "docs/DEVELOPMENT.md"
  
  # Copy configuration files
  copy_file ".rubocop.yml"
  copy_file ".rspec"
  copy_file "docker-compose.yml"
  copy_file "Dockerfile"
  copy_file ".dockerignore"
  copy_file ".github/workflows/ci.yml"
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

        # CORS Configuration
        config.middleware.insert_before 0, Rack::Cors do
          allow do
            origins '*'
            resource '*',
              headers: :any,
              methods: [:get, :post, :put, :patch, :delete, :options, :head],
              expose: ['X-Total-Count', 'X-Page', 'X-Per-Page']
          end
        end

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
          # Add moderator-specific permissions here
        else
          # Regular user permissions
          can :read, User, id: user.id
          can :update, User, id: user.id
          # Add user-specific permissions here
        end
      end
    end
  RUBY
  
  create_file "app/models/ability.rb", ability_model_content, force: true
end

def setup_controllers
  say "Setting up base controllers and concerns...", :green
  
  # Create the Searchable concern first
  searchable_concern_content = <<~RUBY
    module Searchable
      extend ActiveSupport::Concern

      included do
        include Pagy::Backend
      end

      class_methods do
        def searchable_by(search_fields: [], filter_fields: {}, sort_fields: [], per_page: 20)
          @search_config = {
            search_fields: search_fields,
            filter_fields: filter_fields,
            sort_fields: sort_fields,
            per_page: per_page
          }
        end

        def search_config
          @search_config || {}
        end
      end

      def apply_search(scope)
        config = self.class.search_config
        
        # Apply text search
        if params[:search].present? && config[:search_fields].any?
          search_conditions = config[:search_fields].map do |field|
            "\#{field} ILIKE ?"
          end.join(' OR ')
          search_values = ["%\#{params[:search]}%"] * config[:search_fields].length
          scope = scope.where(search_conditions, *search_values)
        end
        
        # Apply filters
        if params[:filter].present? && config[:filter_fields].any?
          params[:filter].each do |field, value|
            next unless config[:filter_fields].key?(field.to_sym)
            
            field_config = config[:filter_fields][field.to_sym]
            scope = apply_filter(scope, field, value, field_config)
          end
        end
        
        # Apply sorting
        if params[:sort].present? && config[:sort_fields].any?
          sort_field = params[:sort].to_s.gsub(/^-/, '')
          sort_direction = params[:sort].to_s.start_with?('-') ? :desc : :asc
          
          if config[:sort_fields].include?(sort_field.to_sym)
            scope = scope.order(sort_field => sort_direction)
          end
        else
          scope = scope.order(created_at: :desc)
        end
        
        # Apply pagination
        per_page = params[:per_page]&.to_i || config[:per_page] || 20
        per_page = [per_page, 100].min # Max 100 per page
        
        pagy(scope, limit: per_page, page: params[:page])
      end

      private

      def apply_filter(scope, field, value, field_config)
        case field_config[:type].to_sym
        when :enum
          scope.where(field => value) if field_config[:values]&.include?(value.to_s)
        when :date, :datetime
          apply_date_filter(scope, field, value)
        when :integer, :decimal, :float
          apply_numeric_filter(scope, field, value)
        when :boolean
          scope.where(field => ActiveModel::Type::Boolean.new.cast(value))
        else
          scope.where(field => value)
        end || scope
      end

      def apply_date_filter(scope, field, value)
        return scope unless value.is_a?(Hash)
        
        if value[:gte].present?
          scope = scope.where("\#{field} >= ?", Date.parse(value[:gte].to_s))
        end
        
        if value[:lte].present?
          scope = scope.where("\#{field} <= ?", Date.parse(value[:lte].to_s))
        end
        
        if value[:eq].present?
          date = Date.parse(value[:eq].to_s)
          scope = scope.where(field => date.beginning_of_day..date.end_of_day)
        end
        
        scope
      rescue ArgumentError
        scope
      end

      def apply_numeric_filter(scope, field, value)
        return scope unless value.is_a?(Hash)
        
        if value[:gte].present?
          scope = scope.where("\#{field} >= ?", value[:gte].to_f)
        end
        
        if value[:lte].present?
          scope = scope.where("\#{field} <= ?", value[:lte].to_f)
        end
        
        if value[:eq].present?
          scope = scope.where(field => value[:eq].to_f)
        end
        
        scope
      end
    end
  RUBY
  
  create_file "app/controllers/concerns/searchable.rb", searchable_concern_content, force: true
  
  # Application Controller
  application_controller_content = <<~RUBY
    class ApplicationController < ActionController::API
      include DeviseTokenAuth::Concerns::SetUserByToken if defined?(DeviseTokenAuth)
      include CanCan::ControllerAdditions
      
      before_action :authenticate_user!, except: [:health]
      before_action :configure_permitted_parameters, if: :devise_controller?

      # JWT Authentication
      def authenticate_user!
        super
      rescue JWT::DecodeError
        render json: { error: 'Invalid token' }, status: :unauthorized
      end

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
  directory "app/controllers/api"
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
end

def setup_devise_controllers
  say "Setting up Devise controllers...", :green
  
  directory "app/controllers/api/v1"
  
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
  
  # Users Controller
  users_controller_content = <<~RUBY
    class Api::V1::UsersController < Api::V1::BaseController
      # Configure searchable options for users
      searchable_by(
        search_fields: [:email],
        filter_fields: {
          role: { type: :enum, values: %w[user moderator admin] },
          created_at: { type: :date }
        },
        sort_fields: [:email, :created_at, :role],
        per_page: 20
      )

      def index
        authorize! :read, User
        @pagy, @users = apply_search(User.all)
        
        render json: {
          data: @users.map { |user| user_data(user) },
          meta: pagy_metadata(@pagy)
        }
      end

      def show
        @user = User.find(params[:id])
        authorize! :read, @user
        
        render json: {
          data: user_data(@user)
        }
      end

      def update
        @user = User.find(params[:id])
        authorize! :update, @user

        if @user.update(user_params)
          render json: {
            data: user_data(@user),
            message: 'User updated successfully'
          }
        else
          render json: {
            errors: @user.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.require(:user).permit(:email, :password, :password_confirmation)
      end

      def user_data(user)
        {
          id: user.id,
          email: user.email,
          role: user.role,
          created_at: user.created_at,
          updated_at: user.updated_at
        }
      end
    end
  RUBY
  
  create_file "app/controllers/api/v1/users_controller.rb", users_controller_content, force: true
end

def setup_generators_and_migrations
  say "Setting up database and generators...", :green
  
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
  
  # Generate ActiveAdmin
  generate "active_admin:install"
  
  # Generate RSpec
  generate "rspec:install"
end

def setup_custom_generators
  say "Setting up custom API resource generator...", :green
  
  # Create lib/generators directory
  directory "lib/generators/api_resource"
  
  # Main generator file
  api_resource_generator_content = <<~RUBY
    require 'rails/generators'
    require 'rails/generators/rails/model/model_generator'

    class ApiResourceGenerator < Rails::Generators::NamedBase
      source_root File.expand_path('templates', __dir__)

      argument :attributes, type: :array, default: [], banner: "field:type field:type"

      class_option :searchable_fields, type: :array, default: [],
                   desc: "Fields to include in search functionality"
      class_option :filter_fields, type: :array, default: [],
                   desc: "Fields to include in filtering (field:type format)"
      class_option :sort_fields, type: :array, default: [],
                   desc: "Fields to allow sorting on"
      class_option :per_page, type: :numeric, default: 20,
                   desc: "Default pagination size"
      class_option :skip_model, type: :boolean, default: false,
                   desc: "Skip generating model"
      class_option :skip_controller, type: :boolean, default: false,
                   desc: "Skip generating controller"
      class_option :skip_routes, type: :boolean, default: false,
                   desc: "Skip adding routes"
      class_option :skip_specs, type: :boolean, default: false,
                   desc: "Skip generating specs"

      def generate_model
        return if options[:skip_model]
        
        say "Creating model #{class_name}...", :green
        
        # Generate the model with UUID primary key
        invoke "model", [name] + formatted_attributes, primary_key_type: :uuid
        
        # Add custom validations and associations
        inject_into_class "app/models/#{file_name}.rb", class_name do
          model_content
        end
      end

      def generate_migration
        return if options[:skip_model]
        
        # Find the migration file and update it if needed
        migration_files = Dir.glob("db/migrate/*_create_#{table_name}.rb")
        if migration_files.any?
          migration_file = migration_files.first
          say "Updating migration #{migration_file}...", :yellow
          
          # Add any custom indexes or constraints
          append_to_file migration_file do
            migration_indexes
          end
        end
      end

      def generate_controller
        return if options[:skip_controller]
        
        say "Creating controller Api::V1::#{class_name.pluralize}Controller...", :green
        
        template "controller.rb.erb",
                 "app/controllers/api/v1/#{file_name.pluralize}_controller.rb"
      end

      def generate_routes
        return if options[:skip_routes]
        
        say "Adding routes for #{name.pluralize}...", :green
        
        route_line = "resources :#{file_name.pluralize}"
        
        # Insert the route inside the API v1 namespace
        insert_into_file "config/routes.rb", after: "authenticate :user do\\n" do
          "        #{route_line}\\n"
        end
      end

      def generate_specs
        return if options[:skip_specs]
        
        say "Creating specs for #{class_name}...", :green
        
        # Model spec
        template "model_spec.rb.erb", "spec/models/#{file_name}_spec.rb"
        
        # Controller spec
        template "controller_spec.rb.erb", 
                 "spec/controllers/api/v1/#{file_name.pluralize}_controller_spec.rb"
        
        # Factory
        template "factory.rb.erb", "spec/factories/#{file_name.pluralize}.rb"
        
        # Request spec
        template "request_spec.rb.erb", 
                 "spec/requests/api/v1/#{file_name.pluralize}_spec.rb"
      end

      def show_usage_instructions
        say "\\n🎉 API Resource #{class_name} generated successfully!", :green
        say "\\n📋 Generated files:", :yellow
        say "  📄 Model:      app/models/#{file_name}.rb"
        say "  🎮 Controller: app/controllers/api/v1/#{file_name.pluralize}_controller.rb"
        say "  🛣️  Routes:     resources :#{file_name.pluralize} (in config/routes.rb)"
        say "  🧪 Specs:      spec/models/#{file_name}_spec.rb"
        say "  🧪 Specs:      spec/controllers/api/v1/#{file_name.pluralize}_controller_spec.rb"
        say "  🏭 Factory:    spec/factories/#{file_name.pluralize}.rb"
        say "  📡 Requests:   spec/requests/api/v1/#{file_name.pluralize}_spec.rb"
        
        say "\\n🚀 Next steps:", :blue
        say "  1. Run: rails db:migrate"
        say "  2. Review and customize the generated files"
        say "  3. Add any additional validations or associations"
        say "  4. Run: bundle exec rspec spec/models/#{file_name}_spec.rb"
        say "  5. Test the API endpoints"
        
        say "\\n🔗 API Endpoints:", :cyan
        say "  GET    /api/v1/#{file_name.pluralize}     # List #{file_name.pluralize}"
        say "  GET    /api/v1/#{file_name.pluralize}/:id # Show #{file_name}"
        say "  POST   /api/v1/#{file_name.pluralize}     # Create #{file_name}"
        say "  PATCH  /api/v1/#{file_name.pluralize}/:id # Update #{file_name}"
        say "  DELETE /api/v1/#{file_name.pluralize}/:id # Delete #{file_name}"
        
        if searchable_fields.any?
          say "\\n🔍 Search Examples:", :magenta
          say "  # Search: GET /api/v1/#{file_name.pluralize}?search=term"
          say "  # Filter: GET /api/v1/#{file_name.pluralize}?filter[field]=value"
          say "  # Sort:   GET /api/v1/#{file_name.pluralize}?sort=field"
          say "  # Page:   GET /api/v1/#{file_name.pluralize}?page=1&per_page=#{options[:per_page]}"
        end
      end

      private

      def formatted_attributes
        attributes.map { |attr| "#{attr.name}:#{attr.type}" }
      end

      def searchable_fields
        @searchable_fields ||= options[:searchable_fields].presence || 
                               attributes.select { |attr| [:string, :text].include?(attr.type) }.map(&:name)
      end

      def filter_fields
        @filter_fields ||= begin
          if options[:filter_fields].any?
            options[:filter_fields].map do |field|
              name, type = field.split(':')
              { name: name, type: type || 'string' }
            end
          else
            attributes.map { |attr| { name: attr.name, type: attr.type.to_s } }
          end
        end
      end

      def sort_fields
        @sort_fields ||= options[:sort_fields].presence || 
                         (attributes.map(&:name) + ['created_at', 'updated_at'])
      end

      def model_content
        content = []
        
        # Add validations for string/text fields
        string_fields = attributes.select { |attr| [:string, :text].include?(attr.type) }
        string_fields.each do |field|
          content << "  validates :#{field.name}, presence: true"
        end
        
        # Add scopes
        content << ""
        content << "  # Scopes"
        content << "  scope :recent, -> { order(created_at: :desc) }"
        
        content.join("\\n")
      end

      def migration_indexes
        indexes = []
        
        # Add indexes for searchable fields
        searchable_fields.each do |field|
          indexes << "    add_index :#{table_name}, :#{field}"
        end
        
        return "" if indexes.empty?
        
        "\\n  # Add indexes for searchable fields\\n" + indexes.join("\\n") + "\\n"
      end
    end
  RUBY
  
  create_file "lib/generators/api_resource/api_resource_generator.rb", api_resource_generator_content, force: true
  
  # Controller template
  controller_template_content = <<~ERB
    class Api::V1::<%= class_name.pluralize %>Controller < Api::V1::BaseController
    <% if searchable_fields.any? || filter_fields.any? || sort_fields.any? -%>
      # Configure searchable options
      searchable_by(
    <% if searchable_fields.any? -%>
        search_fields: [<%= searchable_fields.map { |f| ":#{f}" }.join(', ') %>],
    <% end -%>
    <% if filter_fields.any? -%>
        filter_fields: {
    <% filter_fields.each do |field| -%>
          <%= field[:name] %>: { type: :<%= field[:type] %><%= field[:type] == 'enum' ? ', values: %w[]' : '' %> },
    <% end -%>
          created_at: { type: :date },
          updated_at: { type: :date }
        },
    <% end -%>
    <% if sort_fields.any? -%>
        sort_fields: [<%= sort_fields.map { |f| ":#{f}" }.join(', ') %>],
    <% end -%>
        per_page: <%= options[:per_page] %>
      )
    <% end -%>

      def index
        authorize! :read, <%= class_name %>
    <% if searchable_fields.any? || filter_fields.any? -%>
        @pagy, @<%= file_name.pluralize %> = apply_search(<%= class_name %>.all)
    <% else -%>
        @pagy, @<%= file_name.pluralize %> = pagy(<%= class_name %>.all, limit: <%= options[:per_page] %>)
    <% end -%>
        
        render json: {
          data: @<%= file_name.pluralize %>.map { |<%= file_name %>| <%= file_name %>_data(<%= file_name %>) },
          meta: pagy_metadata(@pagy)
        }
      end

      def show
        @<%= file_name %> = <%= class_name %>.find(params[:id])
        authorize! :read, @<%= file_name %>
        
        render json: {
          data: <%= file_name %>_data(@<%= file_name %>)
        }
      end

      def create
        @<%= file_name %> = <%= class_name %>.new(<%= file_name %>_params)
        authorize! :create, @<%= file_name %>

        if @<%= file_name %>.save
          render json: {
            data: <%= file_name %>_data(@<%= file_name %>),
            message: '<%= class_name %> created successfully'
          }, status: :created
        else
          render json: {
            errors: @<%= file_name %>.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def update
        @<%= file_name %> = <%= class_name %>.find(params[:id])
        authorize! :update, @<%= file_name %>

        if @<%= file_name %>.update(<%= file_name %>_params)
          render json: {
            data: <%= file_name %>_data(@<%= file_name %>),
            message: '<%= class_name %> updated successfully'
          }
        else
          render json: {
            errors: @<%= file_name %>.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      def destroy
        @<%= file_name %> = <%= class_name %>.find(params[:id])
        authorize! :destroy, @<%= file_name %>

        if @<%= file_name %>.destroy
          render json: {
            message: '<%= class_name %> deleted successfully'
          }
        else
          render json: {
            errors: @<%= file_name %>.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def <%= file_name %>_params
        params.require(:<%= file_name %>).permit(<%= attributes.map { |attr| ":#{attr.name}" }.join(', ') %>)
      end

      def <%= file_name %>_data(<%= file_name %>)
        {
          id: <%= file_name %>.id,
    <% attributes.each do |attribute| -%>
          <%= attribute.name %>: <%= file_name %>.<%= attribute.name %>,
    <% end -%>
          created_at: <%= file_name %>.created_at,
          updated_at: <%= file_name %>.updated_at
        }
      end
    end
  ERB
  
  create_file "lib/generators/api_resource/templates/controller.rb.erb", controller_template_content, force: true
  
  # Model spec template
  model_spec_template_content = <<~ERB
    require 'rails_helper'

    RSpec.describe <%= class_name %>, type: :model do
      describe 'validations' do
    <% attributes.select { |attr| [:string, :text].include?(attr.type) }.each do |attr| -%>
        it { should validate_presence_of(:<%= attr.name %>) }
    <% end -%>
      end

      describe 'associations' do
        # Add association tests here
      end

      describe 'scopes' do
        it 'orders by recent first' do
          old_<%= file_name %> = create(:<%= file_name %>, created_at: 1.day.ago)
          new_<%= file_name %> = create(:<%= file_name %>, created_at: 1.hour.ago)
          
          expect(<%= class_name %>.recent).to eq([new_<%= file_name %>, old_<%= file_name %>])
        end
      end

      describe 'factory' do
        it 'creates a valid <%= file_name %>' do
          <%= file_name %> = build(:<%= file_name %>)
          expect(<%= file_name %>).to be_valid
        end
      end
    end
  ERB
  
  create_file "lib/generators/api_resource/templates/model_spec.rb.erb", model_spec_template_content, force: true
  
  # Controller spec template
  controller_spec_template_content = <<~ERB
    require 'rails_helper'

    RSpec.describe Api::V1::<%= class_name.pluralize %>Controller, type: :controller do
      let(:user) { create(:user) }
      let(:<%= file_name %>) { create(:<%= file_name %>) }

      before do
        sign_in user
      end

      describe 'GET #index' do
        it 'returns a successful response' do
          get :index
          expect(response).to have_http_status(:ok)
        end

        it 'returns <%= file_name.pluralize %> data' do
          <%= file_name %>
          get :index
          
          json_response = JSON.parse(response.body)
          expect(json_response['data']).to be_an(Array)
          expect(json_response['meta']).to include('current_page', 'per_page', 'total_count')
        end
      end

      describe 'GET #show' do
        it 'returns a successful response' do
          get :show, params: { id: <%= file_name %>.id }
          expect(response).to have_http_status(:ok)
        end

        it 'returns the <%= file_name %> data' do
          get :show, params: { id: <%= file_name %>.id }
          
          json_response = JSON.parse(response.body)
          expect(json_response['data']['id']).to eq(<%= file_name %>.id)
        end
      end

      describe 'POST #create' do
        let(:valid_attributes) do
          {
    <% attributes.each do |attribute| -%>
            <%= attribute.name %>: <%= case attribute.type
                                      when :string, :text then '"Sample text"'
                                      when :integer then '42'
                                      when :boolean then 'true'
                                      when :decimal, :float then '99.99'
                                      when :date then 'Date.current'
                                      when :datetime then 'Time.current'
                                      else '"sample_value"'
                                      end %><%= ',' unless attribute == attributes.last %>
    <% end -%>
          }
        end

        it 'creates a new <%= file_name %>' do
          expect {
            post :create, params: { <%= file_name %>: valid_attributes }
          }.to change(<%= class_name %>, :count).by(1)
        end

        it 'returns a successful response' do
          post :create, params: { <%= file_name %>: valid_attributes }
          expect(response).to have_http_status(:created)
        end
      end

      describe 'PATCH #update' do
        it 'updates the <%= file_name %>' do
          new_value = 'Updated value'
    <% if attributes.any? { |attr| [:string, :text].include?(attr.type) } -%>
          patch :update, params: { 
            id: <%= file_name %>.id, 
            <%= file_name %>: { <%= attributes.find { |attr| [:string, :text].include?(attr.type) }.name %>: new_value } 
          }
          
          <%= file_name %>.reload
          expect(<%= file_name %>.<%= attributes.find { |attr| [:string, :text].include?(attr.type) }.name %>).to eq(new_value)
    <% end -%>
        end
      end

      describe 'DELETE #destroy' do
        it 'destroys the <%= file_name %>' do
          <%= file_name %> # Create the record
          expect {
            delete :destroy, params: { id: <%= file_name %>.id }
          }.to change(<%= class_name %>, :count).by(-1)
        end
      end
    end
  ERB
  
  create_file "lib/generators/api_resource/templates/controller_spec.rb.erb", controller_spec_template_content, force: true
  
  # Factory template
  factory_template_content = <<~ERB
    FactoryBot.define do
      factory :<%= file_name %> do
    <% attributes.each do |attribute| -%>
        <%= attribute.name %> { <%= case attribute.type
                                   when :string then "Faker::Lorem.word"
                                   when :text then "Faker::Lorem.paragraph"
                                   when :integer then "Faker::Number.number(digits: 3)"
                                   when :boolean then "[true, false].sample"
                                   when :decimal, :float then "Faker::Number.decimal(l_digits: 2, r_digits: 2)"
                                   when :date then "Faker::Date.recent"
                                   when :datetime then "Faker::Time.recent"
                                   when :email then "Faker::Internet.email"
                                   else "Faker::Lorem.word"
                                   end %> }
    <% end -%>

        trait :with_custom_data do
          # Add custom factory traits here
        end
      end
    end
  ERB
  
  create_file "lib/generators/api_resource/templates/factory.rb.erb", factory_template_content, force: true
  
  # Request spec template
  request_spec_template_content = <<~ERB
    require 'rails_helper'

    RSpec.describe 'Api::V1::<%= class_name.pluralize %>', type: :request do
      let(:user) { create(:user) }
      let(:<%= file_name %>) { create(:<%= file_name %>) }
      let(:headers) do
        {
          'Content-Type' => 'application/json',
          'Authorization' => "Bearer #{jwt_token_for(user)}"
        }
      end

      describe 'GET /api/v1/<%= file_name.pluralize %>' do
        it 'returns <%= file_name.pluralize %>' do
          <%= file_name %>
          get '/api/v1/<%= file_name.pluralize %>', headers: headers
          
          expect(response).to have_http_status(:ok)
          json_response = JSON.parse(response.body)
          expect(json_response['data']).to be_an(Array)
        end

    <% if searchable_fields.any? -%>
        it 'supports search functionality' do
          <%= file_name %>
          get '/api/v1/<%= file_name.pluralize %>?search=test', headers: headers
          
          expect(response).to have_http_status(:ok)
        end

        it 'supports filtering' do
          <%= file_name %>
          get '/api/v1/<%= file_name.pluralize %>?filter[id]=#{<%= file_name %>.id}', headers: headers
          
          expect(response).to have_http_status(:ok)
          json_response = JSON.parse(response.body)
          expect(json_response['data'].length).to eq(1)
        end

        it 'supports sorting' do
          get '/api/v1/<%= file_name.pluralize %>?sort=created_at', headers: headers
          
          expect(response).to have_http_status(:ok)
        end

        it 'supports pagination' do
          get '/api/v1/<%= file_name.pluralize %>?page=1&per_page=5', headers: headers
          
          expect(response).to have_http_status(:ok)
          json_response = JSON.parse(response.body)
          expect(json_response['meta']).to include('current_page', 'per_page')
        end
    <% end -%>
      end

      describe 'GET /api/v1/<%= file_name.pluralize %>/:id' do
        it 'returns the <%= file_name %>' do
          get "/api/v1/<%= file_name.pluralize %>/#{<%= file_name %>.id}", headers: headers
          
          expect(response).to have_http_status(:ok)
          json_response = JSON.parse(response.body)
          expect(json_response['data']['id']).to eq(<%= file_name %>.id)
        end
      end

      describe 'POST /api/v1/<%= file_name.pluralize %>' do
        let(:valid_params) do
          {
            <%= file_name %>: {
    <% attributes.each do |attribute| -%>
              <%= attribute.name %>: <%= case attribute.type
                                        when :string, :text then '"Sample text"'
                                        when :integer then '42'
                                        when :boolean then 'true'
                                        when :decimal, :float then '99.99'
                                        when :date then 'Date.current'
                                        when :datetime then 'Time.current'
                                        else '"sample_value"'
                                        end %><%= ',' unless attribute == attributes.last %>
    <% end -%>
            }
          }
        end

        it 'creates a new <%= file_name %>' do
          expect {
            post '/api/v1/<%= file_name.pluralize %>', 
                 params: valid_params.to_json, 
                 headers: headers
          }.to change(<%= class_name %>, :count).by(1)
        end

        it 'returns the created <%= file_name %>' do
          post '/api/v1/<%= file_name.pluralize %>', 
               params: valid_params.to_json, 
               headers: headers
          
          expect(response).to have_http_status(:created)
          json_response = JSON.parse(response.body)
          expect(json_response['data']).to include('id')
        end
      end

      describe 'PATCH /api/v1/<%= file_name.pluralize %>/:id' do
        let(:update_params) do
          {
            <%= file_name %>: {
    <% if attributes.any? { |attr| [:string, :text].include?(attr.type) } -%>
              <%= attributes.find { |attr| [:string, :text].include?(attr.type) }.name %>: 'Updated value'
    <% else -%>
              <%= attributes.first&.name || 'name' %>: 'Updated value'
    <% end -%>
            }
          }
        end

        it 'updates the <%= file_name %>' do
          patch "/api/v1/<%= file_name.pluralize %>/#{<%= file_name %>.id}", 
                params: update_params.to_json, 
                headers: headers
          
          expect(response).to have_http_status(:ok)
        end
      end

      describe 'DELETE /api/v1/<%= file_name.pluralize %>/:id' do
        it 'deletes the <%= file_name %>' do
          <%= file_name %> # Create the record
          expect {
            delete "/api/v1/<%= file_name.pluralize %>/#{<%= file_name %>.id}", headers: headers
          }.to change(<%= class_name %>, :count).by(-1)
        end
      end

      private

      def jwt_token_for(user)
        # This helper method should be defined in your test helpers
        # It should return a valid JWT token for the given user
        JWT.encode({ user_id: user.id }, Rails.application.secret_key_base)
      end
    end
  ERB
  
  create_file "lib/generators/api_resource/templates/request_spec.rb.erb", request_spec_template_content, force: true
end

def setup_rspec
  say "Setting up RSpec configuration...", :green
  
  spec_helper_content = <<~RUBY
    require 'simplecov'
    require 'simplecov-lcov'

    SimpleCov::Formatter::LcovFormatter.config.report_with_single_file = true
    SimpleCov.formatters = [
      SimpleCov::Formatter::HTMLFormatter,
      SimpleCov::Formatter::LcovFormatter
    ]

    SimpleCov.start 'rails' do
      add_filter '/spec/'
      add_filter '/config/'
      add_filter '/vendor/'
      add_filter '/db/'
    end

    require 'webmock/rspec'
    require 'vcr'

    VCR.configure do |config|
      config.cassette_library_dir = 'spec/vcr_cassettes'
      config.hook_into :webmock
      config.configure_rspec_metadata!
      config.default_cassette_options = { record: :once }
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
      config.profile_examples = 10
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
      config.fixture_path = "#{::Rails.root}/spec/fixtures"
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
      config.include Devise::Test::ControllerHelpers, type: :controller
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

def setup_seeds
  say "Setting up seed data...", :green
  
  seeds_content = <<~RUBY
    # This file should contain all the record creation needed to seed the database with its default values.
    # The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

    # Clear existing data in development
    if Rails.env.development?
      puts "🌱 Clearing existing data..."
      User.destroy_all
    end

    puts "🌱 Creating seed data..."

    # Create admin user
    admin = User.create!(
      email: 'admin@example.com',
      password: 'password123',
      password_confirmation: 'password123',
      role: :admin
    )
    puts "✅ Created admin user: #{admin.email}"

    # Create moderator user
    moderator = User.create!(
      email: 'moderator@example.com',
      password: 'password123',
      password_confirmation: 'password123',
      role: :moderator
    )
    puts "✅ Created moderator user: #{moderator.email}"

    # Create regular users
    regular_users = []
    5.times do |i|
      user = User.create!(
        email: "user#{i + 1}@example.com",
        password: 'password123',
        password_confirmation: 'password123',
        role: :user
      )
      regular_users << user
      puts "✅ Created user: #{user.email}"
    end

    puts "🎉 Seed data created successfully!"
    puts ""
    puts "� Database Summary:"
    puts "   Total Users: #{User.count}"
    puts "   Admins: #{User.admin.count}"
    puts "   Moderators: #{User.moderator.count}"
    puts "   Regular Users: #{User.user.count}"
    puts ""
    puts "�📋 Test Accounts:"
    puts "   🔐 Admin:     admin@example.com     / password123"
    puts "   🛡️  Moderator: moderator@example.com / password123"
    puts "   👤 Users:     user1@example.com     / password123"
    puts "              user2@example.com     / password123"
    puts "              user3@example.com     / password123"
    puts "              user4@example.com     / password123"
    puts "              user5@example.com     / password123"
    puts ""
    puts "🔑 To test JWT authentication:"
    puts "   1. POST /api/v1/login with email and password"
    puts "   2. Use the returned JWT token in Authorization header: 'Bearer <token>'"
    puts "   3. Access protected endpoints like GET /api/v1/users"
    puts ""
    puts "📝 Quick test commands:"
    puts "   # Login as admin"
    puts '   curl -X POST http://localhost:3000/api/v1/login -H "Content-Type: application/json" -d \'{"user":{"email":"admin@example.com","password":"password123"}}\''
    puts ""
    puts "   # Get users list (use token from login response)"
    puts '   curl -X GET http://localhost:3000/api/v1/users -H "Authorization: Bearer YOUR_TOKEN_HERE"'
    puts ""
    puts "🌐 Visit http://localhost:3000/api-docs for interactive API documentation"
    puts "⚡ Visit http://localhost:3000/sidekiq for background job monitoring"
  RUBY
  
  create_file "db/seeds.rb", seeds_content, force: true
  
  # Create environment variables example
  env_example_content = <<~ENV
    # Database Configuration
    DATABASE_USERNAME=postgres
    DATABASE_PASSWORD=postgres
    DATABASE_HOST=localhost
    DATABASE_PORT=5432

    # Redis Configuration
    REDIS_URL=redis://localhost:6379/1

    # JWT Configuration
    JWT_SECRET_KEY=your-super-secret-jwt-key-change-this-in-production

    # Rails Configuration
    RAILS_ENV=development
    RAILS_MAX_THREADS=5

    # Sidekiq Configuration
    SIDEKIQ_WEB_USERNAME=admin
    SIDEKIQ_WEB_PASSWORD=password

    # API Rate Limiting
    RACK_ATTACK_ENABLED=true
    RACK_ATTACK_LIMIT=100

    # Development Tools
    BULLET_ENABLED=true
    LOGRAGE_ENABLED=false

    # Production Settings (uncomment for production)
    # RAILS_SERVE_STATIC_FILES=true
    # RAILS_LOG_TO_STDOUT=true
    # FORCE_SSL=true
  ENV
  
  create_file ".env.example", env_example_content, force: true
  
  # Create API test script
  api_test_script = <<~SCRIPT
    #!/bin/bash
    # API Test Script
    # Run this script to test your Rails API endpoints
    
    echo "🚀 Testing Rails API with JWT Authentication"
    echo "============================================="
    echo ""
    
    # Set base URL
    BASE_URL="http://localhost:3000/api/v1"
    
    echo "📝 Registering a new user..."
    REGISTER_RESPONSE=$(curl -s -X POST \
      $BASE_URL/auth/sign_up \
      -H "Content-Type: application/json" \
      -d '{
        "user": {
          "email": "newuser@example.com",
          "password": "password123",
          "password_confirmation": "password123"
        }
      }')
    
    echo "Response: $REGISTER_RESPONSE"
    echo ""
    
    echo "🔐 Logging in with test user..."
    LOGIN_RESPONSE=$(curl -s -X POST \
      $BASE_URL/auth/sign_in \
      -H "Content-Type: application/json" \
      -d '{
        "user": {
          "email": "user1@example.com",
          "password": "password123"
        }
      }' -i)
    
    # Extract token from response headers
    TOKEN=$(echo "$LOGIN_RESPONSE" | grep -i "authorization" | cut -d ":" -f 2 | tr -d " \\r\\n")
    
    echo "Login Response Headers:"
    echo "$LOGIN_RESPONSE" | head -20
    echo ""
    
    if [ -n "$TOKEN" ]; then
      echo "✅ Login successful! Token: $TOKEN"
      echo ""
      
      echo "👤 Getting current user profile..."
      curl -s -X GET \
        $BASE_URL/auth/me \
        -H "Authorization: $TOKEN" \
        -H "Content-Type: application/json" | jq '.'
      echo ""
      
      echo "👥 Getting users list..."
      curl -s -X GET \
        "$BASE_URL/users" \
        -H "Authorization: $TOKEN" \
        -H "Content-Type: application/json" | jq '.'
      echo ""
      
      echo "🔍 Testing search functionality..."
      curl -s -X GET \
        "$BASE_URL/users?search=user&sort=email&page=1" \
        -H "Authorization: $TOKEN" \
        -H "Content-Type: application/json" | jq '.'
      echo ""
      
    else
      echo "❌ Login failed. Please check your credentials and server status."
    fi
    
    echo "🏁 API testing completed!"
    echo ""
    echo "💡 Tips:"
    echo "  - Make sure your Rails server is running: rails server"
    echo "  - Install jq for better JSON formatting: brew install jq"
    echo "  - Check available test accounts in db/seeds.rb"
  SCRIPT
  
  create_file "test_api.sh", api_test_script, force: true
  run "chmod +x test_api.sh"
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
    - **Rate Limiting** with Rack::Attack
    - **Comprehensive Testing** with RSpec
    - **Code Quality** with RuboCop and SimpleCov
    - **UUIDv7** primary keys for all models

    ## Getting Started

    ### Prerequisites

    - Ruby #{RUBY_VERSION}
    - Rails #{Rails::VERSION::STRING}
    - PostgreSQL 12+
    - Redis 6+

    ### Installation

    1. Clone the repository
    ```bash
    git clone <repository_url>
    cd #{Rails.application.class.module_parent_name.underscore}
    ```

    2. Install dependencies
    ```bash
    bundle install
    ```

    3. Setup database
    ```bash
    rails db:create
    rails db:migrate
    rails db:seed
    ```

    4. Start the server
    ```bash
    rails server
    ```

    5. Start Sidekiq (in another terminal)
    ```bash
    bundle exec sidekiq
    ```

    ## Test Accounts

    The seed data creates the following test accounts:

    | Role      | Email                 | Password     |
    |-----------|-----------------------|--------------|
    | Admin     | admin@example.com     | password123  |
    | Moderator | moderator@example.com | password123  |
    | User      | user1@example.com     | password123  |
    | User      | user2@example.com     | password123  |
    | User      | user3@example.com     | password123  |
    | User      | user4@example.com     | password123  |
    | User      | user5@example.com     | password123  |

    ## Authentication Examples

    ### Register New User
    ```bash
    curl -X POST http://localhost:3000/api/v1/auth/sign_up \\
      -H "Content-Type: application/json" \\
      -d '{
        "user": {
          "email": "newuser@example.com",
          "password": "password123",
          "password_confirmation": "password123"
        }
      }'
    ```

    ### Login
    ```bash
    curl -X POST http://localhost:3000/api/v1/auth/sign_in \\
      -H "Content-Type: application/json" \\
      -d '{
        "user": {
          "email": "admin@example.com",
          "password": "password123"
        }
      }' -i
    ```

    ### Use JWT Token
    ```bash
    # Extract Authorization header from login response
    TOKEN="Bearer your_jwt_token_here"
    
    # Access protected endpoints
    curl -X GET http://localhost:3000/api/v1/auth/me \\
      -H "Authorization: $TOKEN"
    
    # Get users list
    curl -X GET http://localhost:3000/api/v1/users \\
      -H "Authorization: $TOKEN"
    ```

    ## Advanced Search & Filtering

    The API includes powerful search and filtering capabilities:

    ```bash
    # Search users by email
    curl -X GET "http://localhost:3000/api/v1/users?search=user" \\
      -H "Authorization: $TOKEN"

    # Filter by role
    curl -X GET "http://localhost:3000/api/v1/users?filter[role]=admin" \\
      -H "Authorization: $TOKEN"

    # Sort and paginate
    curl -X GET "http://localhost:3000/api/v1/users?sort=email&page=1&per_page=5" \\
      -H "Authorization: $TOKEN"

    # Date range filtering
    curl -X GET "http://localhost:3000/api/v1/users?filter[created_at][gte]=2024-01-01" \\
      -H "Authorization: $TOKEN"
    ```

    ## Quick Testing

    Run the included test script:
    ```bash
    ./test_api.sh
    ```

    This script will test registration, login, and basic API endpoints automatically.

    ## API Resource Generator

    The template includes a powerful API resource generator that creates complete CRUD endpoints with authentication, authorization, search, and filtering capabilities.

    ### Basic Usage
    ```bash
    # Generate a basic API resource
    rails generate api_resource Post title:string content:text published:boolean

    # Generate with search capabilities
    rails generate api_resource Article title:string content:text status:string \\
      --searchable_fields=title,content \\
      --filter_fields=status:enum \\
      --sort_fields=title,created_at \\
      --per_page=25
    ```

    ### Generated Files
    - **Model**: `app/models/post.rb` with validations and scopes
    - **Controller**: `app/controllers/api/v1/posts_controller.rb` with full CRUD and search
    - **Routes**: Automatically added to `config/routes.rb`
    - **Specs**: Complete test coverage including model, controller, and request specs
    - **Factory**: FactoryBot factory for testing

    ### Available Options
    - `--searchable_fields`: Fields to include in text search (comma-separated)
    - `--filter_fields`: Fields for filtering with type (field:type format)
    - `--sort_fields`: Fields available for sorting (comma-separated)
    - `--per_page`: Default pagination size (default: 20)
    - `--skip_model`: Skip model generation
    - `--skip_controller`: Skip controller generation
    - `--skip_routes`: Skip route generation
    - `--skip_specs`: Skip test generation

    ### Example Generated API Endpoints
    ```bash
    GET    /api/v1/posts           # List posts with search/filter/pagination
    GET    /api/v1/posts/:id       # Show specific post
    POST   /api/v1/posts           # Create new post
    PATCH  /api/v1/posts/:id       # Update post
    DELETE /api/v1/posts/:id       # Delete post
    
    # Advanced search examples:
    GET /api/v1/posts?search=rails&filter[published]=true&sort=-created_at&page=1
    ```

    ## API Documentation

    Visit `/api-docs` for interactive API documentation powered by Swagger UI.

    ## Testing

    Run the full test suite:
    ```bash
    bundle exec rspec
    ```

    Check code coverage:
    ```bash
    open coverage/index.html
    ```

    ## Development Tools

    - **Code Quality**: `bundle exec rubocop`
    - **Security Scan**: `bundle exec brakeman`
    - **Documentation**: `bundle exec yard`
    - **Performance**: Access `/sidekiq` for job monitoring

    ## Deployment

    This application is Docker-ready and includes Kamal configuration for deployment.

    ```bash
    # Build Docker image
    docker build -t #{Rails.application.class.module_parent_name.underscore} .

    # Deploy with Kamal (Rails 8+)
    kamal deploy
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

def setup_github_actions
  say "Setting up GitHub Actions CI/CD...", :green
  
  directory ".github/workflows"
  
  ci_content = <<~YAML
    name: CI

    on:
      push:
        branches: [ main, develop ]
      pull_request:
        branches: [ main ]

    jobs:
      test:
        runs-on: ubuntu-latest

        services:
          postgres:
            image: postgres:15
            env:
              POSTGRES_PASSWORD: postgres
              POSTGRES_DB: #{Rails.application.class.module_parent_name.underscore}_test
            options: >-
              --health-cmd pg_isready
              --health-interval 10s
              --health-timeout 5s
              --health-retries 5
            ports:
              - 5432:5432

          redis:
            image: redis:7
            options: >-
              --health-cmd "redis-cli ping"
              --health-interval 10s
              --health-timeout 5s
              --health-retries 5
            ports:
              - 6379:6379

        steps:
        - uses: actions/checkout@v4

        - name: Set up Ruby
          uses: ruby/setup-ruby@v1
          with:
            ruby-version: #{RUBY_VERSION}
            bundler-cache: true

        - name: Setup Database
          env:
            DATABASE_HOST: localhost
            DATABASE_PASSWORD: postgres
            RAILS_ENV: test
          run: |
            bundle exec rails db:create
            bundle exec rails db:migrate

        - name: Run RSpec
          env:
            DATABASE_HOST: localhost
            DATABASE_PASSWORD: postgres
            REDIS_URL: redis://localhost:6379/1
            RAILS_ENV: test
          run: bundle exec rspec

        - name: Run RuboCop
          run: bundle exec rubocop

        - name: Run Brakeman
          run: bundle exec brakeman

        - name: Upload Coverage
          uses: codecov/codecov-action@v3
          if: success()
          with:
            file: ./coverage/lcov/#{Rails.application.class.module_parent_name.underscore}.lcov
  YAML
  
  create_file ".github/workflows/ci.yml", ci_content, force: true
end

def setup_gitignore
  say "Setting up .gitignore...", :green
  
  gitignore_content = <<~GITIGNORE
    # Dependencies
    /vendor/bundle/
    /node_modules/

    # Application
    /log/*
    /tmp/*
    !/log/.keep
    !/tmp/.keep
    /storage/*
    !/storage/.keep

    # Database
    /db/*.sqlite3
    /db/*.sqlite3-*

    # Testing
    /coverage/
    /spec/tmp/
    /spec/vcr_cassettes/

    # Environment variables
    .env
    .env.local
    .env.development.local
    .env.test.local
    .env.production.local

    # IDE
    .vscode/
    .idea/
    *.swp
    *.swo

    # OS
    .DS_Store
    Thumbs.db

    # Documentation
    /doc/app/
    /doc/api/

    # Docker
    /volumes/

    # Deployment
    /config/deploy/

    # Secrets
    /config/master.key
    /config/credentials/*.key
  GITIGNORE
  
  create_file ".gitignore", gitignore_content, force: true
end

def final_setup
  say "Running final setup...", :green
  
  # Bundle install
  run "bundle install"
  
  # Setup database
  rails_command "db:create"
  rails_command "db:migrate"
  rails_command "db:seed"
  
  # Generate secret keys
  run "EDITOR='echo \"Devise.secret_key = Rails.application.secret_key_base\"' rails generate devise:install"
  
  # Run RuboCop autocorrect
  run "bundle exec rubocop -A", capture: true
  
  # Initialize git repository
  git :init
  git add: "."
  git commit: %Q{ -m "Initial commit with Rails API JWT template" }
  
  say "🎉 Rails API JWT template setup complete!", :green
  say ""
  say "� Next Steps:", :yellow
  say "  1. Copy environment variables:    cp .env.example .env"
  say "  2. Edit .env with your settings"
  say "  3. Start Rails server:           rails server"
  say "  4. Start Sidekiq (new terminal): bundle exec sidekiq"
  say "  5. Test API endpoints:           ./test_api.sh"
  say ""
  say "🔑 Test Accounts Available:", :cyan
  say "  • Admin:     admin@example.com / password123"
  say "  • Moderator: moderator@example.com / password123"
  say "  • Users:     user1-5@example.com / password123"
  say ""
  say "📚 Documentation & Monitoring:", :blue
  say "  • API Docs:  http://localhost:3000/api-docs"
  say "  • Sidekiq:   http://localhost:4567/sidekiq"
  say "  • Health:    http://localhost:3000/api/v1/health"
  say ""
  say "🛠  Development Commands:", :magenta
  say "  • Run tests:         bundle exec rspec"
  say "  • Code quality:      bundle exec rubocop"
  say "  • Security scan:     bundle exec brakeman"
  say "  • Docker build:      docker-compose up --build"
  say ""
  say "🚀 API Resource Generator:", :green
  say "  • Generate API resource: rails generate api_resource Post title:string content:text published:boolean"
  say "  • With search options:   rails generate api_resource Post title:string --searchable_fields=title,content"
  say "  • With custom filters:   rails generate api_resource Post status:string --filter_fields=status:enum"
  say ""
  say "🚀 Your Rails API is ready for development!", :green
end

# Template execution starts here
say "🚀 Setting up Rails API with JWT Authentication...", :green

add_template_repository_to_source_path
add_gems
setup_database
setup_application_config
setup_routes
setup_models
setup_controllers
setup_devise_controllers
copy_templates if respond_to?(:copy_templates)
setup_generators_and_migrations
setup_custom_generators
setup_seeds
setup_rspec
setup_documentation
setup_docker
setup_github_actions
setup_gitignore
final_setup

say "✅ Template applied successfully!", :green
