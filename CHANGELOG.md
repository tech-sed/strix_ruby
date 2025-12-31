# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0] - 2024-12-31

### Added

- Initial release of StrixRuby client
- OAuth token management with automatic refresh
- Global and per-instance configuration
- `account_id` configurable globally with per-method override
- API endpoints:
  - `list_things` - List all things in an account
  - `list_things_filtered` - List things with type filter
  - `get_trail_locations` - Get trail locations for a thing
  - `get_trail_summarized` - Get summarized trail data
- DateTime/Time parameter support with automatic UTC milliseconds conversion
- Custom error classes:
  - `AuthenticationError` - Invalid credentials
  - `APIError` - API request failures
  - `ConfigurationError` - Missing configuration
  - `TokenExpiredError` - Token expiration issues
- Comprehensive test suite with WebMock
