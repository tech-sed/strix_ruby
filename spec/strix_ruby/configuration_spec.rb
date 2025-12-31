# frozen_string_literal: true

RSpec.describe StrixRuby::Configuration do
  describe "#initialize" do
    it "initializes with nil values" do
      config = described_class.new

      expect(config.base_url).to be_nil
      expect(config.username).to be_nil
      expect(config.password).to be_nil
      expect(config.account_id).to be_nil
    end
  end

  describe "#validate!" do
    it "raises ConfigurationError when base_url is missing" do
      config = described_class.new
      config.username = "user"
      config.password = "pass"

      expect { config.validate! }.to raise_error(StrixRuby::ConfigurationError, /base_url/)
    end

    it "raises ConfigurationError when username is missing" do
      config = described_class.new
      config.base_url = "https://api.example.com"
      config.password = "pass"

      expect { config.validate! }.to raise_error(StrixRuby::ConfigurationError, /username/)
    end

    it "raises ConfigurationError when password is missing" do
      config = described_class.new
      config.base_url = "https://api.example.com"
      config.username = "user"

      expect { config.validate! }.to raise_error(StrixRuby::ConfigurationError, /password/)
    end

    it "returns true when all required fields are present" do
      config = described_class.new
      config.base_url = "https://api.example.com"
      config.username = "user"
      config.password = "pass"

      expect(config.validate!).to be true
    end

    it "does not require account_id" do
      config = described_class.new
      config.base_url = "https://api.example.com"
      config.username = "user"
      config.password = "pass"

      expect(config.validate!).to be true
      expect(config.account_id).to be_nil
    end
  end

  describe "#valid?" do
    it "returns false when configuration is invalid" do
      config = described_class.new
      expect(config.valid?).to be false
    end

    it "returns true when configuration is valid" do
      config = described_class.new
      config.base_url = "https://api.example.com"
      config.username = "user"
      config.password = "pass"

      expect(config.valid?).to be true
    end
  end
end
