# frozen_string_literal: true

module Common
  module Exceptions
    class GatewayTimeout < BaseError
      def initialize(options = {})
        super(options.merge(status: 504, code: "gateway_timeout"))
      end
    end
  end
end
