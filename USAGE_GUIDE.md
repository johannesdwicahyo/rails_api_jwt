# Rails API JWT Template Usage Guide

## Quick Start

Create a new Rails API project with JWT authentication, advanced filtering, and modern tools:

```bash
rails new myapp --api -m https://raw.githubusercontent.com/yourusername/yourrepo/main/rails_api_jwt_template.rb
```

Or use locally:

```bash
rails new myapp --api -m /path/to/rails_api_jwt_template.rb
```

## What Gets Generated

### Core Features
- ✅ **JWT Authentication** with Devise + Devise-JWT
- ✅ **Role-based Authorization** with CanCanCan (admin, moderator, user)
- ✅ **Advanced Filtering** with custom Searchable concern
- ✅ **Pagination** with Pagy
- ✅ **API Documentation** with Rswag/Swagger
- ✅ **Background Jobs** with Sidekiq
- ✅ **Rate Limiting** with Rack::Attack
- ✅ **UUID Primary Keys** for all models
- ✅ **PostgreSQL** as database
- ✅ **Redis** for caching and jobs

### Development Tools
- ✅ **RSpec** testing framework with coverage
- ✅ **Factory Bot** for test data
- ✅ **RuboCop** for code quality
- ✅ **Brakeman** for security scanning
- ✅ **Docker** support with docker-compose
- ✅ **GitHub Actions** CI/CD pipeline

### Generated Structure
```
myapp/
├── app/
│   ├── controllers/
│   │   ├── concerns/
│   │   │   └── searchable.rb              # Advanced filtering
│   │   ├── api/v1/
│   │   │   ├── base_controller.rb         # Base API controller
│   │   │   ├── sessions_controller.rb     # JWT auth
│   │   │   └── registrations_controller.rb
│   │   └── application_controller.rb
│   └── models/
│       ├── user.rb                        # User with roles
│       ├── ability.rb                     # CanCanCan permissions
│       └── application_record.rb          # UUID base model
├── config/
│   └── initializers/                      # All configurations
├── spec/                                  # RSpec test suite
├── docker-compose.yml                     # Development environment
└── README.md                             # Project documentation
```

## Post-Generation Setup

### 1. Start Development Environment

```bash
cd myapp

# Install dependencies
bundle install

# Setup database
rails db:create db:migrate

# Start Rails server
rails server

# Start Sidekiq (in another terminal)
bundle exec sidekiq
```

### 2. Test Authentication

```bash
# Register a new user
curl -X POST http://localhost:3000/api/v1/signup \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "test@example.com",
      "password": "password123",
      "password_confirmation": "password123"
    }
  }'

# Login to get JWT token
curl -X POST http://localhost:3000/api/v1/login \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "test@example.com",
      "password": "password123"
    }
  }'
```

### 3. Use JWT Token

```bash
# Use the JWT token from login response in Authorization header
curl -X GET http://localhost:3000/api/v1/users \
  -H "Authorization: Bearer YOUR_JWT_TOKEN_HERE"
```

## Adding Your Models

### 1. Generate a Model with UUID

```bash
rails generate model Task title:string description:text completed:boolean assignee:references
```

### 2. Create Controller with Searchable

```ruby
# app/controllers/api/v1/tasks_controller.rb
class Api::V1::TasksController < Api::V1::BaseController
  # Configure searchable options
  searchable_by(
    search_fields: [:title, :description],
    filter_fields: {
      completed: { type: :boolean },
      assignee_id: { type: :uuid },
      priority: { type: :enum, values: %w[low medium high] }
    },
    sort_fields: [:title, :created_at, :completed],
    per_page: 25
  )

  def index
    authorize! :read, Task
    @pagy, @tasks = apply_search(Task.all)
    render json: TaskSerializer.new(@tasks, meta: pagy_metadata(@pagy))
  end

  def show
    @task = Task.find(params[:id])
    authorize! :read, @task
    render json: TaskSerializer.new(@task)
  end

  def create
    @task = Task.new(task_params)
    @task.assignee = current_user
    authorize! :create, @task

    if @task.save
      render json: TaskSerializer.new(@task), status: :created
    else
      render json: { errors: @task.errors }, status: :unprocessable_entity
    end
  end

  def update
    @task = Task.find(params[:id])
    authorize! :update, @task

    if @task.update(task_params)
      render json: TaskSerializer.new(@task)
    else
      render json: { errors: @task.errors }, status: :unprocessable_entity
    end
  end

  def destroy
    @task = Task.find(params[:id])
    authorize! :destroy, @task
    @task.destroy
    head :no_content
  end

  private

  def task_params
    params.require(:task).permit(:title, :description, :completed, :priority)
  end
end
```

### 3. Add to Routes

```ruby
# config/routes.rb
Rails.application.routes.draw do
  # ... existing routes ...
  
  namespace :api do
    namespace :v1 do
      # ... existing routes ...
      
      authenticate :user do
        resources :tasks
      end
    end
  end
end
```

## Advanced Filtering Usage

The Searchable concern provides powerful filtering out of the box:

```bash
# Text search
GET /api/v1/tasks?q=urgent

# Filter by completion status
GET /api/v1/tasks?filters[completed]=true

# Filter by priority
GET /api/v1/tasks?filters[priority]=high

# Filter by user
GET /api/v1/tasks?filters[assignee_id]=user-uuid-here

# Combine filters
GET /api/v1/tasks?filters[completed]=false&filters[priority]=high

# Sort results
GET /api/v1/tasks?sort=created_at:desc

# Pagination
GET /api/v1/tasks?page=2&per_page=50

# Combine everything
GET /api/v1/tasks?q=urgent&filters[completed]=false&sort=created_at:desc&page=1&per_page=25
```

## API Documentation

Visit `http://localhost:3000/api-docs` for interactive Swagger UI documentation.

## Testing

```bash
# Run all tests
bundle exec rspec

# Run with coverage
bundle exec rspec --format documentation

# Check code quality
bundle exec rubocop

# Security scan
bundle exec brakeman
```

## Docker Development

```bash
# Start all services
docker-compose up

# Run commands in container
docker-compose exec web rails db:migrate
docker-compose exec web bundle exec rspec
```

## Environment Variables

Create `.env` file for development:

```bash
DATABASE_USERNAME=postgres
DATABASE_PASSWORD=postgres
DATABASE_HOST=localhost
DATABASE_PORT=5432

REDIS_URL=redis://localhost:6379/1

JWT_SECRET_KEY=your-secret-key-here
```

## Production Deployment

The generated app includes Kamal configuration (Rails 8+) and Docker support:

```bash
# Build for production
docker build -t myapp .

# Deploy with Kamal
kamal deploy
```

## Customization

### Update User Roles

Edit `app/models/ability.rb` to customize permissions:

```ruby
class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    if user.admin?
      can :manage, :all
    elsif user.moderator?
      can :read, :all
      can :manage, Task
      can :update, User, id: user.id
    else
      can :read, Task
      can :manage, Task, assignee: user
      can :update, User, id: user.id
    end
  end
end
```

### Add Background Jobs

```ruby
# app/jobs/send_notification_job.rb
class SendNotificationJob < ApplicationJob
  queue_as :default

  def perform(user_id, message)
    user = User.find(user_id)
    # Send notification logic here
  end
end

# Use in controller
SendNotificationJob.perform_later(current_user.id, "Task completed!")
```

### Custom Serializers

```ruby
# app/serializers/task_serializer.rb
class TaskSerializer
  include JSONAPI::Serializer
  
  attributes :title, :description, :completed, :priority, :created_at, :updated_at
  
  belongs_to :assignee, serializer: UserSerializer
  
  attribute :status do |task|
    task.completed? ? 'completed' : 'pending'
  end
end
```

## Support

The template generates a fully functional Rails API. For issues or customizations:

1. Check the generated README.md
2. Review the API documentation at /api-docs
3. Examine the test suite for usage examples
4. Refer to the individual gem documentation for advanced features

## License

Generated projects use MIT License by default.
