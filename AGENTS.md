# AGENTS.md - Development Guidelines for UkrsibAPI

## Commands
- **Build**: `bundle install`
- **Lint**: `bundle exec rubocop` (auto-fix with `bundle exec rubocop -a`)
- **Test**: `bundle exec rspec` (single test: `bundle exec rspec path/to/spec.rb:line_number`)
- **Type check**: `bundle exec srb tc`
- **Default task**: `rake` (runs spec + rubocop)

## Code Style Guidelines
- **Ruby version**: 3.1+
- **String literals**: Double quotes enforced
- **File encoding**: UTF-8 with `# frozen_string_literal: true` at top
- **Dependencies**: Use dry-struct for models, dry-transformer for data transformation
- **HTTP client**: Faraday with JSON middleware
- **Type safety**: Sorbet with RBI files for all dependencies
- **Testing**: RSpec with expect syntax, no monkey patching
- **Architecture**: Resource pattern (BalanceResource, StatementsV3Resource), transformer pattern for data mapping
- **Naming**: CamelCase for classes, snake_case for methods/variables
- **Error handling**: Use structured exceptions with proper error messages