# frozen_string_literal: true

require "faraday"
require "json"

module StrixRuby
  # HTTP connection wrapper using Faraday
  class Connection
    attr_reader :base_url

    def initialize(base_url:)
      @base_url = base_url.chomp("/")
      @connection = build_connection
    end

    # Perform a GET request
    # @param path [String] the API path
    # @param params [Hash] query parameters
    # @param headers [Hash] additional headers
    # @return [Hash] parsed JSON response
    def get(path, params: {}, headers: {})
      response = @connection.get(path) do |req|
        req.params = params unless params.empty?
        headers.each { |key, value| req.headers[key] = value }
      end

      handle_response(response)
    rescue Faraday::ClientError => e
      handle_faraday_error(e)
    end

    # Perform a POST request with form data
    # @param path [String] the API path
    # @param body [Hash] form data
    # @param headers [Hash] additional headers
    # @return [Hash] parsed JSON response
    def post_form(path, body: {}, headers: {})
      response = @connection.post(path) do |req|
        req.headers["Content-Type"] = "application/x-www-form-urlencoded"
        headers.each { |key, value| req.headers[key] = value }
        req.body = URI.encode_www_form(body)
      end

      handle_response(response)
    rescue Faraday::ClientError => e
      handle_faraday_error(e)
    end

    private

    def build_connection
      Faraday.new(url: @base_url) do |conn|
        conn.request :url_encoded
        conn.response :raise_error, include_request: true
        conn.adapter Faraday.default_adapter
        conn.headers["Accept"] = "application/json; charset=utf-8"
      end
    end

    def handle_response(response)
      case response.status
      when 200..299
        parse_json(response.body)
      when 401
        raise AuthenticationError, "Authentication failed (401)"
      else
        raise APIError.new(
          "API request failed with status #{response.status}",
          status: response.status,
          body: response.body
        )
      end
    end

    def handle_faraday_error(error)
      status = error.response&.dig(:status)

      raise AuthenticationError, "Authentication failed (401)" if status == 401

      raise APIError.new(
        error.message,
        status: status,
        body: error.response&.dig(:body)
      )
    end

    def parse_json(body)
      return {} if body.nil? || body.empty?

      JSON.parse(body)
    rescue JSON::ParserError
      { "raw" => body }
    end
  end
end
