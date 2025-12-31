# frozen_string_literal: true

module StrixRuby
  # Main client for interacting with the Strix Integration API
  class Client
    attr_reader :base_url, :account_id

    # Returns the account_id extracted from the JWT token
    # @return [String, nil] the account_id from token's meta.business_account_id
    def token_account_id
      # Ensure token is fetched first
      @token_manager.access_token
      @token_manager.token_account_id
    end

    # Initialize a new client
    # @param base_url [String] the base URL of the API (optional if globally configured)
    # @param username [String] the API username (optional if globally configured)
    # @param password [String] the API password (optional if globally configured)
    # @param account_id [String, Integer] the default account ID (optional)
    def initialize(base_url: nil, username: nil, password: nil, account_id: nil)
      @base_url = base_url || StrixRuby.configuration&.base_url
      @username = username || StrixRuby.configuration&.username
      @password = password || StrixRuby.configuration&.password
      @account_id = account_id || StrixRuby.configuration&.account_id

      validate_configuration!

      @connection = Connection.new(base_url: @base_url)
      @token_manager = TokenManager.new(
        connection: @connection,
        username: @username,
        password: @password
      )
    end

    # List all things in an account
    # @param account_id [String, Integer, nil] the account ID (uses configured account_id if not provided)
    # @return [Hash] the API response with things list
    def list_things(account_id: nil)
      resolved_account_id = resolve_account_id(account_id)
      authenticated_get("/v1.5/accounts/#{resolved_account_id}/things")
    end

    # List things with filters
    # @param account_id [String, Integer, nil] the account ID (uses configured account_id if not provided)
    # @param types [String] thing type filter (e.g., 'mrn:thing:vehicle')
    # @return [Hash] the API response with filtered things list
    def list_things_filtered(types:, account_id: nil)
      resolved_account_id = resolve_account_id(account_id)
      authenticated_get(
        "/v1.5/things",
        params: {
          account_id: resolved_account_id,
          types: types
        }
      )
    end

    # Get trail locations for a thing
    # @param thing_id [String, Integer] the thing ID
    # @param date_from [DateTime, Time] start date (will be converted to UTC milliseconds)
    # @param date_to [DateTime, Time] end date (will be converted to UTC milliseconds)
    # @param limit [Integer] number of results per page (default: 100)
    # @param page [Integer] page number (default: 1)
    # @param type [String] location type filter (default: 'valid')
    # @return [Hash] the API response with trail locations
    def get_trail_locations(thing_id:, date_from:, date_to:, limit: 100, page: 1, type: "valid")
      authenticated_get(
        "/v1.5/things/#{thing_id}/trail_locations",
        params: {
          _from: datetime_to_ms(date_from),
          _to: datetime_to_ms(date_to),
          _limit: limit,
          _page: page,
          _type: type
        }
      )
    end

    # Get summarized trail for a thing
    # @param thing_id [String, Integer] the thing ID
    # @param date_from [DateTime, Time] start date (will be converted to UTC milliseconds)
    # @param date_to [DateTime, Time] end date (will be converted to UTC milliseconds)
    # @param type [String] summary type filter (default: '_valid')
    # @return [Hash] the API response with trail summary
    def get_trail_summarized(thing_id:, date_from:, date_to:, type: "_valid")
      authenticated_get(
        "/v1.5/things/#{thing_id}/trail_summarized",
        params: {
          _from: datetime_to_ms(date_from),
          _to: datetime_to_ms(date_to),
          _type: type
        }
      )
    end

    # Force refresh of the access token
    # @return [String] the new access token
    def refresh_token!
      @token_manager.refresh_token
    end

    # Clear the cached token
    def clear_token!
      @token_manager.clear!
    end

    private

    def validate_configuration!
      missing = []
      missing << "base_url" if @base_url.nil? || @base_url.empty?
      missing << "username" if @username.nil? || @username.empty?
      missing << "password" if @password.nil? || @password.empty?

      return if missing.empty?

      raise ConfigurationError, "Missing configuration: #{missing.join(", ")}"
    end

    def authenticated_get(path, params: {})
      @connection.get(
        path,
        params: params,
        headers: auth_headers
      )
    end

    def auth_headers
      {
        "Authorization" => "Bearer #{@token_manager.access_token}"
      }
    end

    # Resolve account_id with fallback priority:
    # 1. Method parameter
    # 2. Configured account_id
    # 3. Token's meta.business_account_id
    def resolve_account_id(provided_account_id)
      resolved = provided_account_id || @account_id || token_account_id
      unless resolved
        raise ArgumentError,
              "account_id is required (provide as argument, configure globally, or it must be present in token)"
      end

      resolved
    end

    # Convert a DateTime or Time object to UTC milliseconds
    # @param datetime [DateTime, Time, Integer] the datetime to convert
    # @return [Integer] UTC timestamp in milliseconds
    def datetime_to_ms(datetime)
      case datetime
      when Integer
        datetime
      when DateTime
        (datetime.to_time.utc.to_f * 1000).to_i
      when Time
        (datetime.utc.to_f * 1000).to_i
      else
        raise ArgumentError, "Expected DateTime, Time, or Integer, got #{datetime.class}"
      end
    end
  end
end
