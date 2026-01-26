# frozen_string_literal: true

# BAD PATTERN: Play 5 - Map Upstream Network Errors
# This service demonstrates the anti-pattern of mapping all network errors to 500
class HealthcareService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: All Faraday errors become 500 (our fault)
  def fetch_appointments(icn)
    @client.get_veteran(icn)
  rescue Faraday::Error => e
    raise Common::Exceptions::InternalServerError.new(e)
  end

  # BAD: Timeout and connection errors both become 500
  def fetch_prescriptions(icn)
    @client.get_claims(icn)
  rescue Faraday::ClientError, Faraday::ServerError => e
    raise Common::Exceptions::InternalServerError.new(e)
  end
end
