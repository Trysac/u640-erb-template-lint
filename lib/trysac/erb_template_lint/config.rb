# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # The names of all rules.
    RULES = %w[
      unsafe-output unclosed-element image-alt input-label erb-in-script unquoted-attribute ruby-syntax
    ].freeze

    # Rules to skip and the limits applied to untrusted templates.
    Config = Data.define(:disabled_rules, :max_bytes, :max_depth, :max_problems) do
      # @param disabled_rules [Array<String>] rules to skip
      # @param max_bytes [Integer] largest accepted source in bytes
      # @param max_depth [Integer] deepest accepted element nesting
      # @param max_problems [Integer] most problems returned
      # @raise [ConfigError] for an unknown rule or a limit that is not a positive Integer
      def initialize(disabled_rules: [], max_bytes: 1_048_576, max_depth: 256, max_problems: 1000)
        rules = Array(disabled_rules).map(&:to_s)
        unknown = rules - RULES
        raise ConfigError, "unknown rule: #{unknown.first.to_s[0, 60]}" unless unknown.empty?

        [max_bytes, max_depth, max_problems].each do |limit|
          raise ConfigError, "limits must be positive Integers" unless limit.is_a?(Integer) && limit.positive?
        end
        super(disabled_rules: rules.freeze, max_bytes: max_bytes, max_depth: max_depth, max_problems: max_problems)
      end

      # @return [Config] the default configuration
      def self.default
        new
      end

      # @param rule [String] a rule name
      # @return [Boolean] whether the rule is active
      def enabled?(rule)
        !disabled_rules.include?(rule)
      end
    end
  end
end
