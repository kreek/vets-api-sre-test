# frozen_string_literal: true

# GOOD PATTERN: Play 6 - Expected vs Unexpected Errors
# This service demonstrates proper distinction between expected and unexpected errors
class FormUploadService
  ValidationError = Class.new(StandardError)

  def initialize(client = nil)
    @client = client || ExternalService::Client.new
  end

  # GOOD: Only mark 5xx as APM errors
  def upload_form(icn, form_data)
    validate_form!(form_data)
    @client.submit_claim(icn, form_data)
  rescue ValidationError => e
    Rails.logger.warn("Client validation error", exception: e)
    # No span.set_error - expected business outcome
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
  rescue Faraday::Error => e
    span = defined?(Datadog::Tracing) ? Datadog::Tracing.active_span : nil
    span&.set_error(e)  # Only set error for 5xx
    Lighthouse::ServiceException.send_error(e, "form_upload", nil, "/forms")
  end

  # GOOD: Let ExceptionHandling concern decide (no manual APM tagging)
  def process_document(icn, document)
    validate_document!(document)
    @client.submit_claim(icn, document)
  rescue ValidationError => e
    raise Common::Exceptions::UnprocessableEntity.new(detail: e.message)
    # Validation errors propagate to ExceptionHandling, which handles logging/APM
  end

  private

  def validate_form!(data)
    raise ValidationError, "Missing required fields" if data.blank?
  end

  def validate_document!(doc)
    raise ValidationError, "Invalid document format" unless doc.is_a?(Hash)
  end
end
