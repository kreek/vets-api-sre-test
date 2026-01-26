# frozen_string_literal: true

class VeteranClaimsService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Specific exception types, proper error mapping
  def fetch_claims_good(icn)
    @client.get_claims(icn)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout
  rescue Faraday::ConnectionFailed
    raise Common::Exceptions::ServiceUnavailable.new(detail: "Claims service connection failed")
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "veteran_claims_service", nil, "/claims")
  end
end
