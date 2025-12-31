# frozen_string_literal: true

RSpec.describe StrixRuby do
  it "has a version number" do
    expect(StrixRuby::VERSION).to eq("0.0.1")
  end

  describe ".configure" do
    it "allows global configuration" do
      StrixRuby.configure do |config|
        config.base_url = "https://api.example.com"
        config.username = "test_user"
        config.password = "test_password"
      end

      expect(StrixRuby.configuration.base_url).to eq("https://api.example.com")
      expect(StrixRuby.configuration.username).to eq("test_user")
      expect(StrixRuby.configuration.password).to eq("test_password")
    end
  end

  describe ".reset_configuration!" do
    it "resets the configuration to defaults" do
      StrixRuby.configure do |config|
        config.base_url = "https://api.example.com"
      end

      StrixRuby.reset_configuration!

      expect(StrixRuby.configuration.base_url).to be_nil
    end
  end
end
