#!/bin/bash

# Rails API JWT Template - Quick Start Script
# This script helps you quickly generate a new Rails API project

set -e

echo "🚀 Rails API JWT Template - Quick Start"
echo "======================================="
echo ""

# Get app name
read -p "Enter your app name: " APP_NAME

if [ -z "$APP_NAME" ]; then
    echo "❌ App name cannot be empty"
    exit 1
fi

# Check if directory exists
if [ -d "../$APP_NAME" ]; then
    echo "❌ Directory ../$APP_NAME already exists"
    exit 1
fi

echo ""
echo "📦 Generating Rails app: $APP_NAME"
echo "This may take a few minutes..."
echo ""

# Generate the Rails app
rails new "../$APP_NAME" --api -m template.rb

echo ""
echo "🎉 Rails app '$APP_NAME' generated successfully!"
echo ""
echo "📋 Next steps:"
echo "  1. cd ../$APP_NAME"
echo "  2. cp .env.example .env"
echo "  3. Edit .env with your database settings"
echo "  4. rails db:create && rails db:migrate && rails db:seed"
echo "  5. rails server"
echo ""
echo "🔑 Test accounts:"
echo "  • admin@example.com / password123"
echo "  • moderator@example.com / password123"
echo "  • user1-5@example.com / password123"
echo ""
echo "📚 Documentation:"
echo "  • API Docs: http://localhost:3000/api-docs"
echo "  • Sidekiq: http://localhost:4567/sidekiq"
echo ""
echo "🚀 Happy coding!"
