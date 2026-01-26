# frozen_string_literal: true

module Common
  module Exceptions
    class BadRequest < BaseError
      def initialize(options = {})
        super(options.merge(status: 400, code: "bad_request"))
      end
    end
  end
end
