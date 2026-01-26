# frozen_string_literal: true

# GOOD PATTERN: Play 5 - Map Upstream Network Errors
# This service demonstrates proper network error classification
class HealthcareService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Proper network error classification
  def fetch_appointments(icn)
    @client.get_veteran(icn)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout  # 504
  rescue Faraday::ConnectionFailed
    raise Common::Exceptions::ServiceUnavailable.new(detail: "Connection failed")  # 503
  rescue Faraday::ServerError => e
    raise Common::Exceptions::BadGateway.new(detail: "Upstream error: #{e.response[:status]}")  # 502
  rescue Faraday::ClientError => e
    Lighthouse::ServiceException.send_error(e, "healthcare_service", nil, "/appointments")
  end

  # GOOD: Use Lighthouse::ServiceException for automatic status mapping
  def fetch_prescriptions(icn)
    @client.get_claims(icn)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "healthcare_service", nil, "/prescriptions")
  end
end
