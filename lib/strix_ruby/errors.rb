# frozen_string_literal: true

module StrixRuby
  # Custom error classes for the Strix API client
  class Error < StandardError; end

  # Raised when authentication fails (invalid credentials)
  class AuthenticationError < Error
    def initialize(message = "Authentication failed. Please check your credentials.")
      super
    end
  end

  # Raised when the API returns an error response
  class APIError < Error
    attr_reader :status, :body

    def initialize(message = nil, status: nil, body: nil)
      @status = status
      @body = body
      super(message || "API request failed with status #{status}")
    end
  end

  # Raised when the token has expired and cannot be refreshed
  class TokenExpiredError < Error
    def initialize(message = "Token has expired and could not be refreshed.")
      super
    end
  end

  # Raised when configuration is missing or invalid
  class ConfigurationError < Error
    def initialize(message = "Invalid configuration. Please ensure base_url, username, and password are set.")
      super
    end
  end
end
