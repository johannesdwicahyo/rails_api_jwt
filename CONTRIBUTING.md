# Contributing to Rails API JWT Template

Thank you for your interest in contributing to the Rails API JWT Template! 🎉

## How to Contribute

### 1. Reporting Issues

If you find a bug or have a feature request:

1. Check if the issue already exists in [GitHub Issues](https://github.com/yourusername/rails-api-jwt-template/issues)
2. If not, create a new issue with:
   - Clear description of the problem or feature
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - Ruby/Rails version information
   - Any relevant error messages

### 2. Development Setup

1. Fork the repository
2. Clone your fork:
   ```bash
   git clone https://github.com/yourusername/rails-api-jwt-template.git
   cd rails-api-jwt-template
   ```

3. Create a test Rails app to verify the template works:
   ```bash
   rails new test_app --api -m template.rb
   cd test_app
   rails db:create db:migrate db:seed
   rails server
   ```

### 3. Making Changes

1. Create a feature branch:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes to the template files
3. Test your changes by generating a new Rails app
4. Ensure all features work as expected
5. Update documentation if needed

### 4. Testing Guidelines

Before submitting a PR, please test:

- **Template Generation**: Generate a new app and verify it works
- **Authentication**: Test JWT login/logout functionality
- **API Resource Generator**: Generate a resource and test CRUD operations
- **Search & Filtering**: Test the Searchable concern functionality
- **Docker**: Verify Docker configuration works
- **Tests**: Run RSpec tests in generated app

### 5. Pull Request Process

1. Update README.md if you've added features
2. Update CHANGELOG.md with your changes
3. Ensure your code follows Rails conventions
4. Create a pull request with:
   - Clear description of changes
   - Reasoning for the changes
   - Any breaking changes noted

### 6. Code Style

- Follow Rails conventions and best practices
- Use clear, descriptive method and variable names
- Add comments for complex logic
- Keep methods small and focused
- Use consistent indentation (2 spaces)

### 7. Template Structure

The template includes:

- `template.rb` - Main comprehensive template
- `rails_api_jwt_template.rb` - Simplified self-contained template
- `README.md` - Documentation
- `CHANGELOG.md` - Version history
- `CONTRIBUTING.md` - This file
- `LICENSE` - MIT License

### 8. What We're Looking For

- Bug fixes
- Performance improvements
- New generator options
- Better documentation
- Test improvements
- Security enhancements
- Rails/Ruby version updates

### 9. What to Avoid

- Large refactoring without discussion
- Breaking changes without major version bump
- Adding dependencies without clear benefit
- Removing existing functionality without deprecation

## Questions?

If you have questions about contributing:

1. Check existing [Issues](https://github.com/yourusername/rails-api-jwt-template/issues)
2. Start a [Discussion](https://github.com/yourusername/rails-api-jwt-template/discussions)
3. Reach out to the maintainers

## Recognition

Contributors will be:
- Listed in the README
- Mentioned in release notes
- Given credit in commit messages

Thank you for helping make this template better! 🚀
