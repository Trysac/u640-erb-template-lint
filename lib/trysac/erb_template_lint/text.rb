# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Maps character offsets of a text to line and column numbers.
    module Text
      # Finds where every line of a text starts.
      #
      # @param source [String] the text
      # @return [Array<Integer>] the character offset of the start of each line
      def self.line_starts(source)
        starts = [0]
        source.each_char.with_index { |char, index| starts << (index + 1) if char == "\n" }
        starts.freeze
      end

      # Converts an offset to a position.
      #
      # @param starts [Array<Integer>] the result of {line_starts}
      # @param offset [Integer] a character offset, 0 or more
      # @return [Array<Integer>] the 1-based line and column
      # @raise [InputError] when the offset is not a non-negative Integer
      def self.position(starts, offset)
        raise InputError, "offset must be a non-negative Integer" unless offset.is_a?(Integer) && offset >= 0

        next_line = starts.bsearch_index { |start| start > offset } || starts.length
        line_index = next_line - 1
        [line_index + 1, offset - starts[line_index] + 1]
      end
    end
  end
end
