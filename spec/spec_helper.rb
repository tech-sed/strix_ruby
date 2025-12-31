# frozen_string_literal: true

require "strix_ruby"
require "webmock/rspec"

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Reset configuration before each test
  config.before(:each) do
    StrixRuby.reset_configuration!
  end
end

# Disable external HTTP requests
WebMock.disable_net_connect!(allow_localhost: true)

# Helper module for test utilities
module TestHelpers
  BASE_URL = "https://api.strix.example.com"
  USERNAME = "test_user"
  PASSWORD = "test_password"

  # Generate a valid JWT token for testing
  # @param exp [Integer] expiration time (seconds from now or absolute timestamp)
  # @param iat [Integer] issued at time (defaults to now)
  # @param account_id [String] the account_id to include in meta.business_account_id
  # @return [String] a JWT token
  def self.generate_test_token(exp: 3600, iat: nil, account_id: "mrn:account:business:test-account-id")
    iat ||= Time.now.to_i
    payload = {
      "aud" => "com.magenta.public",
      "exp" => exp,
      "groups" => %w[api_clients admin],
      "iat" => iat,
      "id" => 6_713_546_396_026_277,
      "iss" => "test_user",
      "kid" => "83902532",
      "meta" => {
        "business_account_id" => account_id
      },
      "sub" => "test_user"
    }
    JWT.encode(payload, nil, "none")
  end

  # Stub a successful token response
  def stub_token_success(token: nil)
    token ||= TestHelpers.generate_test_token
    stub_request(:post, "#{BASE_URL}/oauth/token")
      .to_return(
        status: 200,
        body: { access_token: token }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  # Stub a failed token response (invalid credentials)
  def stub_token_failure
    stub_request(:post, "#{BASE_URL}/oauth/token")
      .to_return(
        status: 401,
        body: { error: "invalid_credentials" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  # Stub a successful things list response
  def stub_list_things_success(account_id:, things: nil)
    things ||= [
      { "id" => 1, "name" => "Vehicle 1", "type" => "mrn:thing:vehicle" },
      { "id" => 2, "name" => "Vehicle 2", "type" => "mrn:thing:vehicle" }
    ]
    stub_request(:get, "#{BASE_URL}/v1.5/accounts/#{account_id}/things")
      .to_return(
        status: 200,
        body: { things: things }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  # Stub a failed things list response
  def stub_list_things_failure(account_id:, status: 404)
    stub_request(:get, "#{BASE_URL}/v1.5/accounts/#{account_id}/things")
      .to_return(
        status: status,
        body: { error: "Account not found" }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  # Stub a successful filtered things list response
  def stub_list_things_filtered_success(account_id:, types:, things: nil)
    things ||= [
      { "id" => 1, "name" => "Vehicle 1", "type" => "mrn:thing:vehicle" }
    ]
    stub_request(:get, "#{BASE_URL}/v1.5/things")
      .with(query: { "account_id" => account_id.to_s, "types" => types })
      .to_return(
        status: 200,
        body: { things: things }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  # Stub a successful trail locations response
  def stub_trail_locations_success(thing_id:, locations: nil)
    locations ||= [
      { "lat" => -34.6037, "lng" => -58.3816, "timestamp" => 1_704_067_200_000, "speed" => 45 },
      { "lat" => -34.6040, "lng" => -58.3820, "timestamp" => 1_704_067_260_000, "speed" => 50 }
    ]
    stub_request(:get, %r{#{BASE_URL}/v1.5/things/#{thing_id}/trail_locations})
      .to_return(
        status: 200,
        body: { locations: locations }.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end

  # Stub a successful trail summarized response
  def stub_trail_summarized_success(thing_id:, summary: nil)
    summary ||= {
      "max_speed" => 120,
      "distance" => 15_000,
      "time_with_contact_off" => 3600,
      "time_in_movement_and_contact_on" => 7200,
      "time_stopped_and_contact_on" => 1800
    }
    stub_request(:get, %r{#{BASE_URL}/v1.5/things/#{thing_id}/trail_summarized})
      .to_return(
        status: 200,
        body: summary.to_json,
        headers: { "Content-Type" => "application/json" }
      )
  end
end

RSpec.configure do |config|
  config.include TestHelpers
end
