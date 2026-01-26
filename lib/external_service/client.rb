# frozen_string_literal: true

require 'faraday'

module ExternalService
  class Client
    def initialize
      @connection = build_connection
    end

    def get_veteran(icn)
      response = @connection.get("/veteran/#{icn}")
      JSON.parse(response.body)
    end

    def get_claims(icn)
      response = @connection.get("/veteran/#{icn}/claims")
      JSON.parse(response.body)
    end

    def get_file_number(icn)
      response = @connection.get("/veteran/#{icn}/file_number")
      JSON.parse(response.body)
    end

    def submit_claim(icn, data)
      response = @connection.post("/veteran/#{icn}/claims") do |req|
        req.headers['Content-Type'] = 'application/json'
        req.body = data.to_json
      end
      JSON.parse(response.body)
    end

    private

    def build_connection
      Faraday.new(url: Configuration.base_url) do |conn|
        conn.options.timeout = Configuration.timeout
        conn.options.open_timeout = 10
        conn.adapter Faraday.default_adapter
        conn.response :raise_error
      end
    end
  end
end
