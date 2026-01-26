# frozen_string_literal: true

module Common
  module Exceptions
    class BadGateway < BaseError
      def initialize(options = {})
        super(options.merge(status: 502, code: 'bad_gateway'))
      end
    end
  end
end
