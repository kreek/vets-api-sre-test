# frozen_string_literal: true

module Lighthouse
  class ServiceException < Common::Exceptions::ServiceError
    ERROR_MAP = {
      400 => Common::Exceptions::BadRequest,
      401 => Common::Exceptions::BadRequest,
      403 => Common::Exceptions::BadRequest,
      404 => Common::Exceptions::BadRequest,
      413 => Common::Exceptions::BadRequest,
      422 => Common::Exceptions::UnprocessableEntity,
      429 => Common::Exceptions::ServiceUnavailable,
      500 => Common::Exceptions::InternalServerError,
      502 => Common::Exceptions::BadGateway,
      503 => Common::Exceptions::ServiceUnavailable,
      504 => Common::Exceptions::GatewayTimeout
    }.freeze

    attr_reader :status, :original_body, :original_status

    def initialize(error)
      @original_body = parse_body(error)
      @original_status = error.respond_to?(:response) ? error.response&.dig(:status) : nil
      @status = map_status(@original_status)
      super(error, detail: build_detail)
    end

    class << self
      def send_error(error, service_name, key, endpoint)
        status = error.respond_to?(:response) ? error.response&.dig(:status) : 500
        exception_class = ERROR_MAP[status] || Common::Exceptions::InternalServerError

        Rails.logger.warn(
          "#{service_name} service error",
          status: status,
          endpoint: endpoint,
          key: key,
          message: error.message
        )

        if exception_class == Common::Exceptions::InternalServerError
          raise exception_class.new(error, detail: "#{service_name} service error: #{error.message}")
        else
          raise exception_class.new(detail: "#{service_name} service error: #{error.message}")
        end
      end
    end

    private

    def parse_body(error)
      return {} unless error.respond_to?(:response) && error.response

      body = error.response[:body]
      return {} if body.blank?

      JSON.parse(body)
    rescue JSON::ParserError
      { raw: body }
    end

    def map_status(original_status)
      ERROR_MAP.key?(original_status) ? ERROR_MAP[original_status] : 500
    end

    def build_detail
      @original_body.dig("errors", 0, "detail") || @original_body["message"] || "Service error"
    end
  end
end
