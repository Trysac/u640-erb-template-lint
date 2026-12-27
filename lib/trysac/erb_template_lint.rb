# frozen_string_literal: true

require_relative "erb_template_lint/version"
require_relative "erb_template_lint/error"
require_relative "erb_template_lint/text"
require_relative "erb_template_lint/problem"
require_relative "erb_template_lint/config"
require_relative "erb_template_lint/template"
require_relative "erb_template_lint/html_scanner"
require_relative "erb_template_lint/flow_rules"
require_relative "erb_template_lint/element_rules"
require_relative "erb_template_lint/syntax_rules"
require_relative "erb_template_lint/analyzer"
require_relative "erb_template_lint/runner"

module Trysac
  # Linter for ERB templates: unsafe output, broken HTML nesting and basic accessibility faults.
  # It works on text only, never executes a template and loads no web framework.
  module ErbTemplateLint
    # Lints one template.
    #
    # @param source [String] the template text
    # @param path [String] the name used in the reported problems
    # @param config [Config] rules and limits
    # @return [Array<Problem>] the problems, ordered by line and column
    # @raise [InputError] when the arguments have the wrong type or the text is not valid UTF-8
    # @raise [LimitError] when the source or its nesting exceeds a configured limit
    # @raise [ConfigError] when config is not a Config
    def self.lint(source, path: "(template)", config: Config.default)
      raise InputError, "source must be a String" unless source.is_a?(String)
      raise InputError, "path must be a String" unless path.is_a?(String)
      raise ConfigError, "config must be a Config" unless config.is_a?(Config)

      Analyzer.new(source, path, config).call
    end
  end
end
