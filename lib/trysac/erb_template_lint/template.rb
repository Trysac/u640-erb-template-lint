# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Separates the ERB tags of a template from its HTML and keeps every position.
    module Template
      # The character that replaces ERB tags in the masked HTML (newlines are kept).
      MASK = "\u0001"
      # An ERB tag: optional marker (`==`, `=`, `-`, `#`), the code, and the closing `%>`.
      ERB_RE = /<%(?!%)(==|=|-|#)?(.*?)-?%>/m
      # How a tag marker maps to a tag kind.
      KINDS = { "=" => :output, "==" => :raw_output, "#" => :comment }.freeze

      # One ERB tag with its position.
      Tag = Data.define(:kind, :code, :offset, :line, :column, :end_line)
      # The tags, the HTML with tags masked (same offsets as the source) and the line starts.
      Parsed = Data.define(:tags, :masked, :starts)

      # @param source [String] the template text
      # @return [Parsed] the ERB tags and the masked HTML
      def self.parse(source)
        starts = Text.line_starts(source)
        tags = []
        source.scan(ERB_RE) do
          match = Regexp.last_match
          tags << build_tag(match, starts)
        end
        masked = source.gsub(ERB_RE) { |tag| tag.gsub(/[^\n]/, MASK) }
        Parsed.new(tags: tags.freeze, masked: masked, starts: starts)
      end

      # @return [Tag] the tag for a match
      def self.build_tag(match, starts)
        line, column = Text.position(starts, match.begin(0))
        end_line, = Text.position(starts, match.end(0) - 1)
        Tag.new(kind: KINDS.fetch(match[1], :code), code: match[2].strip, offset: match.begin(0),
                line: line, column: column, end_line: end_line)
      end
      private_class_method :build_tag
    end
  end
end
