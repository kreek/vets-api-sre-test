# frozen_string_literal: true

# BAD PATTERN: Play 7 - Don't Catch, Log, and Re-raise
# This service demonstrates the anti-pattern of catch-log-reraise duplication
class CemeteryService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: Manual backtrace logging duplicates APM
  def fetch_cemeteries
    @client.get_veteran("cemeteries")
  rescue => e
    Rails.logger.error "Cemetery service error: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")  # APM already captures backtraces
    raise
  end

  # BAD: Catch and re-raise without adding context
  def fetch_cemetery_details(id)
    @client.get_veteran(id)
  rescue => e
    Rails.logger.error("Failed to fetch cemetery: #{e.class}")
    raise  # Just re-raising without adding meaningful context
  end
end
