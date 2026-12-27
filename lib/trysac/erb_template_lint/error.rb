# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Base error of the library; every error has a stable machine-readable code.
    class Error < ArgumentError
      # @return [String] the stable error code
      attr_reader :code

      # @param message [String] a message (cut to 200 characters)
      # @param code [String] the stable code
      def initialize(message = "erb-template-lint error", code: "error")
        super(message.to_s[0, 200])
        @code = code
      end
    end

    # Raised for input of the wrong type or encoding (code `invalid_input`).
    class InputError < Error
      # @param message [String] a message
      def initialize(message = "invalid input")
        super(message, code: "invalid_input")
      end
    end

    # Raised when a size or depth limit is exceeded (code `limit_exceeded`).
    class LimitError < Error
      # @param message [String] a message
      def initialize(message = "limit exceeded")
        super(message, code: "limit_exceeded")
      end
    end

    # Raised for an invalid configuration (code `invalid_config`).
    class ConfigError < Error
      # @param message [String] a message
      def initialize(message = "invalid configuration")
        super(message, code: "invalid_config")
      end
    end
  end
end
