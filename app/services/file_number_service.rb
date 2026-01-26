# frozen_string_literal: true

# BAD PATTERN: Play 1 - Never Use Bare Rescues
# This service demonstrates the anti-pattern of using bare rescues
class FileNumberService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: Bare rescue catches all StandardError (including NoMethodError from typos)
  def fetch_file_number(icn)
    @client.get_file_number(icn)
  rescue => e
    Rails.logger.warn("Failed to fetch file number: #{e}")
    nil
  end
end
