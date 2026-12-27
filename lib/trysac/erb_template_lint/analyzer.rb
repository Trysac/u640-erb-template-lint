# frozen_string_literal: true

# Namespace of the gem.
module Trysac
  module ErbTemplateLint
    # Runs every rule over one template. Ruby code is parsed with Prism and never executed.
    class Analyzer
      include FlowRules
      include ElementRules
      include SyntaxRules

      # Output calls that skip HTML escaping.
      UNSAFE_CALL = /\Araw[\s(]|\.html_safe\b/
      # A comment that hides rules on the next line.
      DIRECTIVE = /\Aerb-lint:disable\s+(.+)\z/m

      # @param source [String] the template text
      # @param path [String] the path reported in problems
      # @param config [Config] rules and limits
      def initialize(source, path, config)
        @config = config
        @path = path
        @source = normalize(source)
        @parsed = Template.parse(@source)
        @problems = []
        @suppressed = {}
      end

      # @return [Array<Problem>] the problems of the template
      def call
        check_tags
        check_syntax
        check_html
        finish
      end

      private

      def normalize(source)
        raise LimitError, "source exceeds #{@config.max_bytes} bytes" if source.bytesize > @config.max_bytes

        text = source.dup.force_encoding(Encoding::UTF_8)
        raise InputError, "source is not valid UTF-8" unless text.valid_encoding?

        text
      end

      def add_at(offset, rule, message)
        line, column = Text.position(@parsed.starts, offset)
        add(rule, line, column, message)
      end

      def add_at_tag(tag, rule, message)
        add(rule, tag.line, tag.column, message)
      end

      def add(rule, line, column, message)
        @problems << Problem.new(path: @path, line: line, column: column, rule: rule, message: message[0, 200])
      end

      def check_tags
        @parsed.tags.each do |tag|
          if tag.kind == :comment
            directive(tag)
          elsif unsafe?(tag)
            add_at_tag(tag, "unsafe-output", "output is not HTML-escaped")
          end
        end
      end

      def unsafe?(tag)
        tag.kind == :raw_output || (tag.kind == :output && UNSAFE_CALL.match?(tag.code))
      end

      def directive(tag)
        match = DIRECTIVE.match(tag.code)
        return unless match

        (@suppressed[tag.end_line + 1] ||= []).concat(match[1].split(/[\s,]+/))
      end

      def check_html
        result = HtmlScanner.scan(@parsed.masked)
        check_scripts(result.scripts)
        reset_state
        sorted_events(result).each { |event| handle(event) }
        @stack.each { |element| report_unclosed(element) }
        check_inputs
      end

      def sorted_events(result)
        (result.events + control_events).sort_by.with_index { |event, index| [event.offset, index] }
      end

      def reset_state
        @stack = []
        @frames = []
        @inputs = []
        @label_fors = []
      end

      def finish
        kept = @problems.uniq.select { |problem| active?(problem) }
        kept.sort_by.with_index { |problem, index| [problem.line, problem.column, index] }
            .first(@config.max_problems).freeze
      end

      def active?(problem)
        @config.enabled?(problem.rule) && !(@suppressed[problem.line] || []).include?(problem.rule)
      end
    end
  end
end
