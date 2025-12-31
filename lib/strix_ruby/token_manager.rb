# frozen_string_literal: true

require "base64"
require "jwt"

module StrixRuby
  # Manages OAuth token lifecycle: obtains, caches, and refreshes tokens
  class TokenManager
    # Buffer time (in seconds) before actual expiration to refresh token
    EXPIRATION_BUFFER = 60

    # The account_id extracted from the token's meta.business_account_id
    attr_reader :token_account_id

    def initialize(connection:, username:, password:)
      @connection = connection
      @username = username
      @password = password
      @current_token = nil
      @expires_at = nil
      @token_account_id = nil
    end

    # Get a valid access token, refreshing if necessary
    # @return [String] the access token
    def access_token
      refresh_token if token_expired?
      @current_token
    end

    # Force a token refresh
    # @return [String] the new access token
    def refresh_token
      response = request_new_token
      @current_token = response["access_token"]
      extract_token_data(@current_token)
      @current_token
    end

    # Check if the current token is expired or not present
    # @return [Boolean] true if token needs refresh
    def token_expired?
      return true if @current_token.nil? || @expires_at.nil?

      Time.now.to_i >= (@expires_at - EXPIRATION_BUFFER)
    end

    # Clear the cached token
    def clear!
      @current_token = nil
      @expires_at = nil
      @token_account_id = nil
    end

    private

    def request_new_token
      auth_header = "Basic #{Base64.strict_encode64("#{@username}:#{@password}")}"

      @connection.post_form(
        "/oauth/token",
        body: {
          grant_type: "password",
          user: @username,
          password: @password,
          scope: "all"
        },
        headers: {
          "Authorization" => auth_header
        }
      )
    end

    def extract_token_data(token)
      # Decode JWT without verification to extract claims
      # The token signature is verified by the server
      decoded = JWT.decode(token, nil, false)
      payload = decoded.first

      @expires_at = extract_expiration(payload)
      @token_account_id = extract_account_id(payload)
    rescue JWT::DecodeError
      # If we can't decode the token, assume it expires in 1 hour
      @expires_at = Time.now.to_i + 3600
      @token_account_id = nil
    end

    def extract_expiration(payload)
      # exp can be relative (seconds) or absolute (timestamp)
      exp_value = payload["exp"]

      if exp_value < 100_000_000 # Relative expiration (seconds from iat)
        iat = payload["iat"] || Time.now.to_i
        iat + exp_value
      else
        exp_value
      end
    end

    def extract_account_id(payload)
      # Extract account_id from meta.business_account_id
      payload.dig("meta", "business_account_id")
    end
  end
end
