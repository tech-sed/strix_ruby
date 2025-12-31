# frozen_string_literal: true

RSpec.describe StrixRuby::Client do
  let(:base_url) { TestHelpers::BASE_URL }
  let(:username) { TestHelpers::USERNAME }
  let(:password) { TestHelpers::PASSWORD }
  let(:account_id) { "12345" }
  let(:thing_id) { "67890" }

  let(:client) do
    described_class.new(
      base_url: base_url,
      username: username,
      password: password,
      account_id: account_id
    )
  end

  before do
    # Stub token for all authenticated requests
    stub_token_success
  end

  describe "#initialize" do
    it "creates a client with provided configuration" do
      expect(client.base_url).to eq(base_url)
      expect(client.account_id).to eq(account_id)
    end

    it "uses global configuration when not provided" do
      StrixRuby.configure do |config|
        config.base_url = base_url
        config.username = username
        config.password = password
        config.account_id = "global_account"
      end

      global_client = described_class.new
      expect(global_client.base_url).to eq(base_url)
      expect(global_client.account_id).to eq("global_account")
    end

    it "raises ConfigurationError when required config is missing" do
      expect { described_class.new }.to raise_error(StrixRuby::ConfigurationError)
    end
  end

  describe "#list_things" do
    context "with valid response" do
      it "returns the list of things" do
        stub_list_things_success(account_id: account_id)

        response = client.list_things
        expect(response).to have_key("things")
        expect(response["things"]).to be_an(Array)
      end

      it "uses configured account_id by default" do
        stub = stub_list_things_success(account_id: account_id)

        client.list_things

        expect(stub).to have_been_requested
      end

      it "allows overriding account_id" do
        other_account = "99999"
        stub = stub_list_things_success(account_id: other_account)

        client.list_things(account_id: other_account)

        expect(stub).to have_been_requested
      end
    end

    context "without configured account_id" do
      let(:token_account_id) { "mrn:account:business:test-account-id" }
      let(:client_without_account) do
        described_class.new(
          base_url: base_url,
          username: username,
          password: password
        )
      end

      it "uses account_id from token's meta.business_account_id" do
        stub = stub_list_things_success(account_id: token_account_id)

        response = client_without_account.list_things
        expect(response).to have_key("things")
        expect(stub).to have_been_requested
      end

      it "exposes token_account_id accessor" do
        expect(client_without_account.token_account_id).to eq(token_account_id)
      end
    end

    context "with invalid response" do
      it "raises APIError on failure" do
        stub_list_things_failure(account_id: account_id)

        expect { client.list_things }.to raise_error(StrixRuby::APIError)
      end
    end
  end

  describe "#list_things_filtered" do
    let(:types) { "mrn:thing:vehicle" }

    context "with valid response" do
      it "returns filtered things" do
        stub_list_things_filtered_success(account_id: account_id, types: types)

        response = client.list_things_filtered(types: types)
        expect(response).to have_key("things")
      end

      it "uses configured account_id by default" do
        stub = stub_list_things_filtered_success(account_id: account_id, types: types)

        client.list_things_filtered(types: types)

        expect(stub).to have_been_requested
      end
    end
  end

  describe "#get_trail_locations" do
    let(:date_from) { DateTime.new(2024, 1, 1, 12, 0, 0, "+00:00") }
    let(:date_to) { DateTime.new(2024, 1, 1, 13, 0, 0, "+00:00") }

    context "with valid response" do
      it "returns trail locations" do
        stub_trail_locations_success(thing_id: thing_id)

        response = client.get_trail_locations(
          thing_id: thing_id,
          date_from: date_from,
          date_to: date_to
        )

        expect(response).to have_key("locations")
        expect(response["locations"]).to be_an(Array)
      end

      it "accepts DateTime objects for date parameters" do
        stub = stub_trail_locations_success(thing_id: thing_id)

        client.get_trail_locations(
          thing_id: thing_id,
          date_from: date_from,
          date_to: date_to
        )

        expect(stub).to have_been_requested
      end

      it "accepts Time objects for date parameters" do
        stub = stub_trail_locations_success(thing_id: thing_id)

        client.get_trail_locations(
          thing_id: thing_id,
          date_from: Time.now - 3600,
          date_to: Time.now
        )

        expect(stub).to have_been_requested
      end

      it "accepts Integer timestamps for date parameters" do
        stub = stub_trail_locations_success(thing_id: thing_id)

        client.get_trail_locations(
          thing_id: thing_id,
          date_from: 1_704_067_200_000,
          date_to: 1_704_070_800_000
        )

        expect(stub).to have_been_requested
      end
    end

    context "with optional parameters" do
      it "passes limit, page, and type parameters" do
        stub_trail_locations_success(thing_id: thing_id)

        response = client.get_trail_locations(
          thing_id: thing_id,
          date_from: date_from,
          date_to: date_to,
          limit: 50,
          page: 2,
          type: "all"
        )

        expect(response).to have_key("locations")
      end
    end
  end

  describe "#get_trail_summarized" do
    let(:date_from) { DateTime.new(2024, 1, 1, 12, 0, 0, "+00:00") }
    let(:date_to) { DateTime.new(2024, 1, 1, 13, 0, 0, "+00:00") }

    context "with valid response" do
      it "returns trail summary" do
        stub_trail_summarized_success(thing_id: thing_id)

        response = client.get_trail_summarized(
          thing_id: thing_id,
          date_from: date_from,
          date_to: date_to
        )

        expect(response).to have_key("max_speed")
        expect(response).to have_key("distance")
      end
    end
  end

  describe "#refresh_token!" do
    it "forces a token refresh" do
      stub = stub_token_success

      client.refresh_token!
      client.refresh_token!

      expect(stub).to have_been_requested.twice
    end
  end

  describe "#clear_token!" do
    it "clears the cached token" do
      stub = stub_token_success

      # First request uses token
      stub_list_things_success(account_id: account_id)
      client.list_things

      # Clear token
      client.clear_token!

      # Next request should fetch new token
      client.list_things

      # Token should have been requested twice
      expect(stub).to have_been_requested.twice
    end
  end
end
