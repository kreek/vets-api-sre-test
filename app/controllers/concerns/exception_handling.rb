# frozen_string_literal: true

module ExceptionHandling
  extend ActiveSupport::Concern

  included do
    rescue_from Common::Exceptions::BaseError, with: :render_error
    rescue_from StandardError, with: :render_internal_error
  end

  private

  def render_error(error)
    render json: { errors: error.errors.map(&:to_h) }, status: error.status_code
  end

  def render_internal_error(error)
    Rails.logger.error("Unhandled exception: #{error.class} - #{error.message}")
    Rails.logger.error(error.backtrace.first(10).join("\n"))

    render json: {
      errors: [ {
        code: "internal_server_error",
        detail: "An unexpected error occurred",
        status: "500"
      } ]
    }, status: :internal_server_error
  end
end
