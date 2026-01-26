# frozen_string_literal: true

module Common
  module Exceptions
    class ServiceError < BaseError
      attr_reader :original_error

      def initialize(original_error = nil, options = {})
        @original_error = original_error
        super(options)
      end
    end
  end
end
