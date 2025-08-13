# Rails API JWT Template

A comprehensive Rails application template for creating production-ready API-only applications with JWT authentication, advanced filtering, role-based authorization, and modern development tools.

[![Rails](https://img.shields.io/badge/Rails-8.0+-red.svg)](https://rubyonrails.org/)
[![Ruby](https://img.shields.io/badge/Ruby-3.2+-red.svg)](https://www.ruby-lang.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## ✨ Features

### 🔐 Authentication & Authorization
- **JWT Authentication** with Devise + Devise-JWT
- **Role-based Authorization** with CanCanCan (admin, moderator, user)
- **Secure Token Management** with automatic blacklisting
- **User Registration & Login** endpoints

### 🔍 Advanced API Features
- **Powerful Search & Filtering** with custom Searchable concern
- **Smart Pagination** with Pagy
- **Flexible Sorting** with multiple field support
- **Date Range Filtering** for time-based queries
- **Enum Filtering** for categorical data

### 🛠 Development Tools
- **RSpec Testing Framework** with 100% coverage setup
- **FactoryBot** for test data generation
- **RuboCop** for code style enforcement
- **Brakeman** for security vulnerability scanning
- **SimpleCov** for code coverage reporting
- **API Documentation** with Rswag/Swagger

### 🚀 Production Ready
- **Docker** configuration with multi-stage builds
- **GitHub Actions** CI/CD pipeline
- **Kamal** deployment setup (Rails 8)
- **Background Jobs** with Sidekiq
- **Rate Limiting** with Rack::Attack
- **CORS** configuration
- **Health Check** endpoints
- **Structured Logging**

### �� API Resource Generator
- **Custom Generator** for creating complete CRUD APIs
- **Automatic Route Generation**
- **Complete Test Suite** generation
- **Search & Filter** configuration
- **Authorization** setup

## 🚀 Quick Start

### Option 1: Direct from GitHub (Recommended)

\`\`\`bash
rails new myapp --api -m https://raw.githubusercontent.com/yourusername/rails-api-jwt-template/main/template.rb
\`\`\`

### Option 2: Clone and Use Locally

\`\`\`bash
# Clone the template repository
git clone https://github.com/yourusername/rails-api-jwt-template.git
cd rails-api-jwt-template

# Generate a new Rails app with the template
rails new ../myapp --api -m template.rb

# Navigate to your new app
cd ../myapp
\`\`\`

### Option 3: Simplified Template

For a more lightweight version:

\`\`\`bash
rails new myapp --api -m https://raw.githubusercontent.com/yourusername/rails-api-jwt-template/main/rails_api_jwt_template.rb
\`\`\`

## 📋 Post-Generation Setup

After generating your new Rails app:

### 1. Environment Configuration
\`\`\`bash
cd myapp
cp .env.example .env
# Edit .env with your database and other settings
\`\`\`

### 2. Database Setup
\`\`\`bash
rails db:create
rails db:migrate
rails db:seed
\`\`\`

### 3. Start Development Servers
\`\`\`bash
# Terminal 1: Rails server
rails server

# Terminal 2: Background jobs
bundle exec sidekiq
\`\`\`

### 4. Test the API
\`\`\`bash
# Run the included test script
./test_api.sh

# Or manually test authentication
curl -X POST http://localhost:3000/api/v1/auth/sign_in \\
  -H "Content-Type: application/json" \\
  -d '{"user": {"email": "admin@example.com", "password": "password123"}}' -i
\`\`\`

## 🔑 Default Test Accounts

The template creates these test accounts automatically:

| Email | Password | Role | Description |
|-------|----------|------|-------------|
| admin@example.com | password123 | admin | Full system access |
| moderator@example.com | password123 | moderator | Content moderation |
| user1-5@example.com | password123 | user | Regular users |

## 🎯 API Resource Generator

Generate complete CRUD APIs with authentication, search, and filtering:

### Basic Usage
\`\`\`bash
# Generate a basic API resource
rails generate api_resource Post title:string content:text published:boolean
\`\`\`

### Advanced Usage with Search & Filtering
\`\`\`bash
rails generate api_resource Article title:string content:text status:string \\
  --searchable_fields=title,content \\
  --filter_fields=status:enum,created_at:date \\
  --sort_fields=title,created_at \\
  --per_page=25
\`\`\`

### Generated Files
- ✅ **Model** with validations and scopes
- ✅ **Controller** with full CRUD operations
- ✅ **Routes** automatically added
- ✅ **RSpec Tests** (model, controller, request specs)
- ✅ **FactoryBot Factory** for testing

### Generated API Endpoints
\`\`\`bash
GET    /api/v1/posts           # List with search/filter/pagination
GET    /api/v1/posts/:id       # Show specific post
POST   /api/v1/posts           # Create new post
PATCH  /api/v1/posts/:id       # Update post
DELETE /api/v1/posts/:id       # Delete post
\`\`\`

### Advanced Query Examples
\`\`\`bash
# Search by text
GET /api/v1/posts?search=rails

# Filter by status
GET /api/v1/posts?filter[published]=true

# Sort by date (descending)
GET /api/v1/posts?sort=-created_at

# Combine search, filter, sort, and pagination
GET /api/v1/posts?search=rails&filter[published]=true&sort=-created_at&page=1&per_page=10
\`\`\`

## 📚 API Documentation

After starting your server, visit:

- **Interactive API Docs**: http://localhost:3000/api-docs
- **OpenAPI JSON**: http://localhost:3000/api-docs.json
- **Sidekiq Monitoring**: http://localhost:4567/sidekiq

## 🧪 Testing

The template includes comprehensive testing setup:

\`\`\`bash
# Run all tests
bundle exec rspec

# Run with coverage
COVERAGE=true bundle exec rspec

# Run specific test types
bundle exec rspec spec/models/
bundle exec rspec spec/controllers/
bundle exec rspec spec/requests/

# Code quality checks
bundle exec rubocop
bundle exec brakeman
\`\`\`

## 🐳 Docker Support

The template includes Docker configuration:

\`\`\`bash
# Start all services
docker-compose up --build

# Run in background
docker-compose up -d

# View logs
docker-compose logs -f web
\`\`\`

## 🚀 Deployment

### GitHub Actions CI/CD
The template includes a complete CI/CD pipeline that:
- Runs tests on every push/PR
- Checks code quality with RuboCop
- Performs security scans with Brakeman
- Uploads coverage reports

### Kamal Deployment (Rails 8)
\`\`\`bash
# Configure deployment
kamal setup

# Deploy to production
kamal deploy

# Check deployment status
kamal app status
\`\`\`

## 🔧 Environment Variables

Key environment variables to configure:

\`\`\`env
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/myapp_development

# JWT Authentication
DEVISE_JWT_SECRET_KEY=your_super_secret_jwt_key_here

# Redis (for Sidekiq)
REDIS_URL=redis://localhost:6379/0

# Rate Limiting
RACK_ATTACK_LIMIT=100
RACK_ATTACK_PERIOD=300

# CORS
ALLOWED_ORIGINS=http://localhost:3001,https://yourfrontend.com
\`\`\`

## 📖 Authentication Examples

### User Registration
\`\`\`bash
curl -X POST http://localhost:3000/api/v1/auth/sign_up \\
  -H "Content-Type: application/json" \\
  -d '{
    "user": {
      "email": "newuser@example.com",
      "password": "password123",
      "password_confirmation": "password123"
    }
  }'
\`\`\`

### User Login
\`\`\`bash
curl -X POST http://localhost:3000/api/v1/auth/sign_in \\
  -H "Content-Type: application/json" \\
  -d '{
    "user": {
      "email": "admin@example.com",
      "password": "password123"
    }
  }' -i
\`\`\`

### Using JWT Token
\`\`\`bash
# Extract Authorization header from login response
TOKEN="Bearer your_jwt_token_here"

# Access protected endpoints
curl -X GET http://localhost:3000/api/v1/users \\
  -H "Authorization: $TOKEN"
\`\`\`

## 🏗 Project Structure

\`\`\`
myapp/
├── app/
│   ├── controllers/
│   │   ├── concerns/
│   │   │   └── searchable.rb           # Advanced filtering logic
│   │   ├── api/v1/
│   │   │   ├── base_controller.rb      # Base API controller
│   │   │   ├── users_controller.rb     # User management
│   │   │   ├── sessions_controller.rb  # Authentication
│   │   │   └── registrations_controller.rb
│   │   └── application_controller.rb
│   ├── models/
│   │   ├── application_record.rb       # Base model with UUID
│   │   ├── user.rb                     # User model with roles
│   │   └── ability.rb                  # CanCanCan permissions
│   └── ...
├── config/
│   ├── routes.rb                       # API routes configuration
│   ├── database.yml                    # PostgreSQL configuration
│   └── ...
├── spec/                               # RSpec test suite
├── lib/generators/api_resource/        # Custom API generator
├── docker-compose.yml                  # Docker configuration
├── .github/workflows/ci.yml            # GitHub Actions
├── test_api.sh                         # API testing script
└── README.md                           # Project documentation
\`\`\`

## 🤝 Contributing

1. Fork this repository
2. Create a feature branch (\`git checkout -b feature/amazing-feature\`)
3. Commit your changes (\`git commit -m 'Add amazing feature'\`)
4. Push to the branch (\`git push origin feature/amazing-feature\`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## ⭐ Show Your Support

If this template helped you build amazing APIs, please give it a star! ⭐

## 🆘 Support

- Create an [Issue](https://github.com/yourusername/rails-api-jwt-template/issues) for bug reports or feature requests
- Check out the [Discussions](https://github.com/yourusername/rails-api-jwt-template/discussions) for questions and community support

## 🙏 Acknowledgments

- [Rails Team](https://rubyonrails.org/) for the amazing framework
- [Devise](https://github.com/heartcombo/devise) for authentication
- [CanCanCan](https://github.com/CanCanCommunity/cancancan) for authorization
- [Pagy](https://github.com/ddnexus/pagy) for pagination
- [RSpec](https://github.com/rspec/rspec-rails) for testing

---

**Happy API Building&& ls -la* 🚀

Built with ❤️ for the Rails community
