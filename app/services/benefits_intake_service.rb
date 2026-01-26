# frozen_string_literal: true

# GOOD PATTERN: Play 4 - Classify Errors Honestly
# This service demonstrates proper error classification based on "who fixes this?"
class BenefitsIntakeService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Status code matches who needs to fix it
  def process_intake(user, claim_data)
    validate_user!(user)
    @client.submit_claim(user.icn, claim_data)
  rescue ArgumentError, ActiveModel::ValidationError => e
    # Client sent bad data - they fix it (422)
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
  rescue Faraday::TimeoutError
    raise Common::Exceptions::GatewayTimeout  # Upstream slow - 504
  rescue Faraday::ClientError, Faraday::ServerError => e
    Lighthouse::ServiceException.send_error(e, "benefits_intake", nil, "/intake")
    # NoMethodError will raise as 500 - we fix it
  end

  # GOOD: Only catch validation errors for 422
  def validate_and_submit(user, data)
    validate_data!(data)
    @client.submit_claim(user.icn, data)
  rescue ArgumentError => e
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
    # Don't rescue other errors - let them propagate as 500 or 5xx
  end

  private

  def validate_user!(user)
    raise ArgumentError, "User is required" if user.nil?
  end

  def validate_data!(data)
    raise ArgumentError, "Missing required field" if data[:ssn].blank?
  end
end
