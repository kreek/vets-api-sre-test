# frozen_string_literal: true

module Api
  module V1
    class VeteransController < ApplicationController
      include ExceptionHandling

      before_action :set_icn

      # GET /api/v1/veterans/:id/claims_good
      # Demonstrates GOOD error handling patterns
      def claims_good
        data = fetch_claims_properly(@icn)
        render json: { data: data }
      end

      # GET /api/v1/veterans/:id/claims_bad
      # Demonstrates BAD error handling patterns (bare rescue, swallowing errors)
      def claims_bad
        data = fetch_claims_badly(@icn)
        render json: { data: data }
      end

      # GET /api/v1/veterans/:id/file_number_good
      # Demonstrates GOOD network error mapping
      def file_number_good
        data = fetch_file_number_properly(@icn)
        render json: { data: data }
      end

      # GET /api/v1/veterans/:id/file_number_bad
      # Demonstrates BAD network error mapping (all errors → 500)
      def file_number_bad
        data = fetch_file_number_badly(@icn)
        render json: { data: data }
      end

      private

      def set_icn
        @icn = params[:id]
      end

      # GOOD: Specific exception types, proper error propagation
      def fetch_claims_properly(icn)
        client.get_claims(icn)
      rescue Faraday::TimeoutError
        raise Common::Exceptions::GatewayTimeout
      rescue Faraday::ConnectionFailed
        raise Common::Exceptions::ServiceUnavailable.new(detail: "Connection to claims service failed")
      rescue Faraday::ServerError => e
        Lighthouse::ServiceException.send_error(e, "claims", nil, "/claims")
      end

      # BAD: Bare rescue, swallows errors, loses context
      def fetch_claims_badly(icn)
        client.get_claims(icn)
      rescue => e
        Rails.logger.warn("Claims failed: #{e}")
        nil
      end

      # GOOD: Proper network error classification
      def fetch_file_number_properly(icn)
        client.get_file_number(icn)
      rescue Faraday::TimeoutError
        raise Common::Exceptions::GatewayTimeout  # 504
      rescue Faraday::ConnectionFailed
        raise Common::Exceptions::ServiceUnavailable.new(detail: "Connection failed")  # 503
      rescue Faraday::ServerError => e
        raise Common::Exceptions::BadGateway.new(detail: "Upstream error: #{e.response[:status]}")  # 502
      end

      # BAD: All errors become 500
      def fetch_file_number_badly(icn)
        client.get_file_number(icn)
      rescue Faraday::Error => e
        raise Common::Exceptions::InternalServerError.new(e)
      end

      def client
        @client ||= ExternalService::Client.new
      end
    end
  end
end
