# frozen_string_literal: true

# GOOD PATTERN: Play 1 - Never Use Bare Rescues
# This service demonstrates proper exception handling with specific exception types
class FileNumberService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Catches only expected errors, lets bugs raise to APM
  def fetch_file_number(icn)
    @client.get_file_number(icn)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout
  rescue Faraday::ConnectionFailed
    raise Common::Exceptions::ServiceUnavailable.new(detail: "BGS unavailable")
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "file_number_service", nil, "/file_number")
  end
end
