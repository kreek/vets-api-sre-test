# frozen_string_literal: true

module Common
  module Exceptions
    class UnprocessableEntity < BaseError
      def initialize(options = {})
        super(options.merge(status: 422, code: "unprocessable_entity"))
      end
    end
  end
end
