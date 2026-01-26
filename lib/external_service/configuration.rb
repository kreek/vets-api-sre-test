# frozen_string_literal: true

module ExternalService
  class Configuration
    SETTINGS = {
      base_url: ENV.fetch('EXTERNAL_SERVICE_URL', 'https://httpbin.org'),
      timeout: ENV.fetch('EXTERNAL_SERVICE_TIMEOUT', 30).to_i
    }.freeze

    def self.base_url
      SETTINGS[:base_url]
    end

    def self.timeout
      SETTINGS[:timeout]
    end
  end
end
