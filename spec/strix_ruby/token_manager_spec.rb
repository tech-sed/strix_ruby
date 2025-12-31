# frozen_string_literal: true

RSpec.describe StrixRuby::TokenManager do
  let(:base_url) { TestHelpers::BASE_URL }
  let(:username) { TestHelpers::USERNAME }
  let(:password) { TestHelpers::PASSWORD }
  let(:connection) { StrixRuby::Connection.new(base_url: base_url) }
  let(:token_manager) { described_class.new(connection: connection, username: username, password: password) }

  describe "#access_token" do
    context "with valid credentials" do
      it "returns the access token" do
        stub_token_success

        expect(token_manager.access_token).to be_a(String)
        expect(token_manager.access_token).not_to be_empty
      end

      it "caches the token on subsequent calls" do
        stub = stub_token_success

        # First call - should make HTTP request
        token_manager.access_token

        # Second call - should use cached token
        token_manager.access_token

        # Should only have made one request
        expect(stub).to have_been_requested.once
      end
    end

    context "with invalid credentials" do
      it "raises AuthenticationError" do
        stub_token_failure

        expect { token_manager.access_token }.to raise_error(StrixRuby::AuthenticationError)
      end
    end
  end

  describe "#token_expired?" do
    it "returns true when no token is present" do
      expect(token_manager.token_expired?).to be true
    end

    it "returns false when token is valid" do
      # Token with 1 hour expiration
      token = TestHelpers.generate_test_token(exp: 3600)
      stub_token_success(token: token)

      token_manager.access_token

      expect(token_manager.token_expired?).to be false
    end

    it "returns true when token is about to expire" do
      # Token that expires in 30 seconds (less than buffer)
      iat = Time.now.to_i
      token = TestHelpers.generate_test_token(exp: 30, iat: iat)
      stub_token_success(token: token)

      token_manager.access_token

      expect(token_manager.token_expired?).to be true
    end
  end

  describe "#refresh_token" do
    it "fetches a new token" do
      stub = stub_token_success

      token_manager.refresh_token
      token_manager.refresh_token

      # Should have made two requests
      expect(stub).to have_been_requested.twice
    end
  end

  describe "#clear!" do
    it "clears the cached token" do
      stub_token_success

      token_manager.access_token
      expect(token_manager.token_expired?).to be false

      token_manager.clear!
      expect(token_manager.token_expired?).to be true
    end
  end
end
