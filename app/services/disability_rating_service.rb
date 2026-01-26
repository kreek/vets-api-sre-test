# frozen_string_literal: true

# GOOD PATTERN: Play 3 - Preserve Error Context
# This service demonstrates proper exception context preservation
class DisabilityRatingService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Use Lighthouse::ServiceException to preserve context and map status
  def fetch_rating(icn)
    @client.get_veteran(icn)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "disability_rating_service", nil, "/rating")
  end

  # GOOD: Re-raise without wrapping if not adding context
  def fetch_combined_rating(icn)
    @client.get_veteran(icn)
  rescue Faraday::Error
    raise  # Original exception preserved with full backtrace
  end
end
