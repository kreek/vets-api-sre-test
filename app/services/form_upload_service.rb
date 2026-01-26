# frozen_string_literal: true

# BAD PATTERN: Play 6 - Expected vs Unexpected Errors
# This service demonstrates the anti-pattern of treating 4xx as APM errors
class FormUploadService
  ValidationError = Class.new(StandardError)

  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # BAD: Marks validation error (expected) as APM error
  def upload_form(icn, form_data)
    validate_form!(form_data)
    @client.submit_claim(icn, form_data)
  rescue ValidationError => e
    span = defined?(Datadog::Tracing) ? Datadog::Tracing.active_span : nil
    span&.set_error(e)  # Floods APM dashboard with expected errors
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
  end

  # BAD: Rails.logger.error for validation failures
  def process_document(icn, document)
    validate_document!(document)
    @client.submit_claim(icn, document)
  rescue ValidationError => e
    Rails.logger.error("Form validation failed: #{e.message}")  # Should be warn for 4xx
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
  end

  private

  def validate_form!(data)
    raise ValidationError, "Missing required fields" if data.blank?
  end

  def validate_document!(doc)
    raise ValidationError, "Invalid document format" unless doc.is_a?(Hash)
  end
end
