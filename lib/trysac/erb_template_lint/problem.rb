# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # One finding: where it is, which rule found it and why.
    Problem = Data.define(:path, :line, :column, :rule, :message) do
      # @return [String] `path:line:column rule message`
      def to_s
        "#{path}:#{line}:#{column} #{rule} #{message}"
      end
    end
  end
end
