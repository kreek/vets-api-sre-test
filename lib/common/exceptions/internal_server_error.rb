# frozen_string_literal: true

module Common
  module Exceptions
    class InternalServerError < BaseError
      attr_reader :original_error

      def initialize(original_error = nil, options = {})
        @original_error = original_error
        super(options.merge(status: 500, code: "internal_server_error"))
      end
    end
  end
end
