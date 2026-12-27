# frozen_string_literal: true

require "prism"

module Trysac
  module ErbTemplateLint
    # Checks the Ruby code of the tags with Prism; the code is never executed.
    module SyntaxRules
      private

      def check_syntax
        tags = @parsed.tags.reject { |tag| tag.kind == :comment }
        return if tags.empty?

        error = syntax_error("def __erb;#{ruby_program(tags)}\nend")
        return unless error

        add_at_tag(syntax_tag(tags, error.location.start_line), "ruby-syntax", "Ruby syntax error")
      end

      def syntax_tag(tags, line)
        tags.rfind { |candidate| candidate.line <= line } || tags.first
      end

      def syntax_error(program)
        Prism.parse(program).errors.min_by { |error| error.location.start_offset }
      end

      def ruby_program(tags)
        program = +""
        tags.each do |tag|
          program << ("\n" * [tag.line - 1 - program.count("\n"), 0].max)
          program << statement(tag)
        end
        program
      end

      def statement(tag)
        text = tag.kind == :code ? tag.code : "_ = #{tag.code}"
        text + (text.include?("#") ? "\n" : ";")
      end
    end
  end
end
