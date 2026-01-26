# frozen_string_literal: true

module Common
  module Exceptions
    class BaseError < StandardError
      attr_reader :detail, :source, :code, :status

      def initialize(options = {})
        @detail = options[:detail]
        @source = options[:source]
        @code = options[:code] || self.class.name.demodulize.underscore
        @status = options[:status] || default_status
        super(options[:message] || i18n_message)
      end

      def errors
        [ serializable_error ]
      end

      def serializable_error
        SerializableError.new(
          code: code,
          detail: detail || i18n_detail,
          source: source,
          status: status.to_s
        )
      end

      def status_code
        status
      end

      private

      def i18n_key
        "common.exceptions.#{code}"
      end

      def i18n_message
        I18n.t("#{i18n_key}.title", default: code.titleize)
      end

      def i18n_detail
        I18n.t("#{i18n_key}.detail", default: nil)
      end

      def default_status
        500
      end
    end
  end
end
