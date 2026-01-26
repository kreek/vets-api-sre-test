# frozen_string_literal: true

# BAD PATTERN: Play 2 - Don't Swallow Errors
# This service demonstrates the anti-pattern of swallowing errors
class AppealsService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: Swallows timeout, returns nil (looks like "no appeals found")
  def fetch_appeals(icn)
    @client.get_claims(icn)
  rescue
    nil
  end

  # BAD: Logs but still swallows the error
  def fetch_appeal_status(icn, appeal_id)
    @client.get_claims(icn)
  rescue => e
    Rails.logger.warn("Appeal status lookup failed: #{e.message}")
    nil
  end
end
