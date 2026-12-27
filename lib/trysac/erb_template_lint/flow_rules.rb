# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Follows Ruby blocks so that conditional HTML parts do not give false alarms.
    module FlowRules
      # Ruby keywords that open a block.
      BLOCK_OPEN = /\A(?:if|unless|case|while|until|for|begin)\b/
      # A trailing do block.
      DO_BLOCK = /\bdo\s*(?:\|[^|]*\|)?\z/
      # Ruby keywords that start another branch of a block.
      BRANCH = /\A(?:else|elsif|when|rescue|ensure)\b/
      # The Ruby keyword that closes a block.
      BLOCK_END = /\Aend\b/
      # A Ruby block in the template: the stack before it and the stacks of its branches.
      Frame = Struct.new(:snapshot, :branches, :has_else)

      private

      def control_events
        @parsed.tags.filter_map do |tag|
          type, name = classify(tag)
          HtmlScanner::Event.new(type: type, name: name, offset: tag.offset) if type
        end
      end

      def classify(tag)
        code = tag.code
        return nil if tag.kind == :comment

        if tag.kind == :code
          return [:frame_open, code[/\A\w+/]] if BLOCK_OPEN.match?(code)
          return [:frame_mid, code[/\A\w+/]] if BRANCH.match?(code)
          return [:frame_end, "end"] if BLOCK_END.match?(code)
        end
        [:frame_open, "block"] if DO_BLOCK.match?(code)
      end

      def handle(event)
        case event.type
        when :open then open_element(event)
        when :close then close_element(event)
        when :frame_open then @frames << Frame.new(@stack.dup, [], event.name == "begin")
        when :frame_mid then next_branch(event)
        when :frame_end then merge_frame
        end
      end

      def next_branch(event)
        frame = @frames.last
        return unless frame

        frame.branches << @stack
        frame.has_else = true if event.name == "else"
        @stack = frame.snapshot.dup
      end

      def merge_frame
        frame = @frames.pop
        return unless frame

        frame.branches << @stack
        frame.branches << frame.snapshot unless frame.has_else
        @stack = common_prefix(frame.branches)
      end

      def common_prefix(branches)
        prefix = []
        branches.first.each_with_index do |element, index|
          break unless branches.all? { |branch| branch[index]&.name == element.name }

          prefix << element
        end
        prefix
      end
    end
  end
end
