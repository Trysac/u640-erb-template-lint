# frozen_string_literal: true

require "rake"
require_relative "../erb_template_lint"

module Trysac
  module ErbTemplateLint
    # Defines the Rake task `erb:lint`: prints `path:line:column rule message` and exits with 1 on problems.
    class RakeTask
      # Where templates are looked for by default.
      DEFAULT_PATTERNS = ["app/views/**/*.erb"].freeze

      # @param name [String] the task name
      # @param patterns [Array<String>] file glob patterns
      # @param config [Config] rules and limits
      # @param out [#puts] where problems are printed
      def initialize(name: "erb:lint", patterns: DEFAULT_PATTERNS, config: Config.default, out: $stdout)
        @patterns = patterns
        @config = config
        @out = out
        task = Rake::Task.define_task(name) { execute }
        task.add_description("Lint ERB templates")
      end

      private

      def execute
        status = Runner.run(@patterns, config: @config, out: @out)
        exit(status) unless status.zero?
      end
    end
  end
end
