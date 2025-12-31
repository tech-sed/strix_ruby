# frozen_string_literal: true

require_relative "strix_ruby/version"
require_relative "strix_ruby/errors"
require_relative "strix_ruby/configuration"
require_relative "strix_ruby/connection"
require_relative "strix_ruby/token_manager"
require_relative "strix_ruby/client"

# StrixRuby is a Ruby client for the Strix Integration API
#
# @example Global configuration
#   StrixRuby.configure do |config|
#     config.base_url = "https://api.example.com"
#     config.username = "your_username"
#     config.password = "your_password"
#   end
#
#   client = StrixRuby::Client.new
#   things = client.list_things(account_id: 123)
#
# @example Instance configuration
#   client = StrixRuby::Client.new(
#     base_url: "https://api.example.com",
#     username: "your_username",
#     password: "your_password"
#   )
#   things = client.list_things(account_id: 123)
#
module StrixRuby
  class << self
    attr_accessor :configuration

    # Configure StrixRuby globally
    # @yield [Configuration] the configuration object
    # @example
    #   StrixRuby.configure do |config|
    #     config.base_url = "https://api.example.com"
    #     config.username = "your_username"
    #     config.password = "your_password"
    #   end
    def configure
      self.configuration ||= Configuration.new
      yield(configuration)
    end

    # Reset the configuration to defaults
    def reset_configuration!
      self.configuration = Configuration.new
    end
  end
end
