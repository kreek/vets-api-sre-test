# frozen_string_literal: true

# GOOD PATTERN: Play 2 - Don't Swallow Errors
# This service demonstrates proper error propagation
class AppealsService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Raises so APM sees it and caller knows what happened
  def fetch_appeals(icn)
    @client.get_claims(icn)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout
  rescue Faraday::ConnectionFailed
    raise Common::Exceptions::ServiceUnavailable.new(detail: "Appeals service connection failed")
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "appeals_service", nil, "/appeals")
  end

  # GOOD: Let it bubble up if controller handles it
  def fetch_appeal_status(icn, appeal_id)
    @client.get_claims(icn)
    # No rescue - let exceptions propagate to controller exception handling
  end
end
