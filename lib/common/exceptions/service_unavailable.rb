# frozen_string_literal: true

module Common
  module Exceptions
    class ServiceUnavailable < BaseError
      def initialize(options = {})
        super(options.merge(status: 503, code: 'service_unavailable'))
      end
    end
  end
end
