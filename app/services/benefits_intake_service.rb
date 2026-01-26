# frozen_string_literal: true

# BAD PATTERN: Play 4 - Classify Errors Honestly
# This service demonstrates the anti-pattern of misclassifying errors
class BenefitsIntakeService
  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: All failures become 422 (client error) even when it's our bug
  def process_intake(user, claim_data)
    user.first_name  # Could be NoMethodError if user is nil
    @client.submit_claim(user.icn, claim_data)
  rescue => e
    raise Common::Exceptions::UnprocessableEntity.new(detail: "Could not process intake")
  end

  # BAD: Broad rescue returning 422 for all failures
  def validate_and_submit(user, data)
    validate_data!(data)
    @client.submit_claim(user.icn, data)
  rescue => e
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
  end

  private

  def validate_data!(data)
    raise ArgumentError, "Missing required field" if data[:ssn].blank?
  end
end
