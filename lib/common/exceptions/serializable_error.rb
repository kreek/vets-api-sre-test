# frozen_string_literal: true

module Common
  module Exceptions
    class SerializableError
      attr_reader :code, :detail, :source, :status

      def initialize(code:, detail:, source:, status:)
        @code = code
        @detail = detail
        @source = source
        @status = status
      end

      def to_h
        {
          code: code,
          detail: detail,
          source: source,
          status: status
        }.compact
      end
    end
  end
end
