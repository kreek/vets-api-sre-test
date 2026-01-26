# frozen_string_literal: true

# GOOD PATTERN: Play 7 - Don't Catch, Log, and Re-raise
# This service demonstrates proper exception handling without duplication
class CemeteryService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Let APM capture it naturally - no rescue needed
  def fetch_cemeteries
    @client.get_veteran("cemeteries")
    # Exception propagates to Rails error handler -> APM captures automatically
  end

  # GOOD: Only catch when adding meaningful context
  def fetch_cemetery_details(id)
    @client.get_veteran(id)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout
  rescue Faraday::ConnectionFailed
    raise Common::Exceptions::ServiceUnavailable.new(
      detail: "NCA cemetery database unavailable"
    )
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "cemetery_service", nil, "/cemeteries")
  end
end
