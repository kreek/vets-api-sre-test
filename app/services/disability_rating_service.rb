# frozen_string_literal: true

# BAD PATTERN: Play 3 - Preserve Error Context
# This service demonstrates the anti-pattern of destroying error context
class DisabilityRatingService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: Destroys exception type, backtrace, and response data
  def fetch_rating(icn)
    @client.get_veteran(icn)
  rescue => e
    raise "error: #{e}"
  end

  # BAD: Loses HTTP status from response
  def fetch_combined_rating(icn)
    @client.get_veteran(icn)
  rescue Faraday::ClientError => e
    raise Common::Exceptions::ServiceError.new(nil, detail: e.message)
  end
end
