# frozen_string_literal: true

module StrixRuby
  # Configuration class for storing API credentials and settings
  class Configuration
    attr_accessor :base_url, :username, :password, :account_id

    def initialize
      @base_url = nil
      @username = nil
      @password = nil
      @account_id = nil
    end

    # Validates that all required configuration is present
    # @return [Boolean] true if configuration is valid
    # @raise [ConfigurationError] if configuration is invalid
    def validate!
      missing = []
      missing << "base_url" if base_url.nil? || base_url.empty?
      missing << "username" if username.nil? || username.empty?
      missing << "password" if password.nil? || password.empty?

      raise ConfigurationError, "Missing configuration: #{missing.join(", ")}" unless missing.empty?

      true
    end

    # Check if configuration is valid without raising
    # @return [Boolean] true if configuration is valid
    def valid?
      validate!
      true
    rescue ConfigurationError
      false
    end
  end
end
