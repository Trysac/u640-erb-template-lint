# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Element nesting, image and input rules.
    module ElementRules
      # Input types that need no label.
      NO_LABEL_TYPES = %w[hidden submit button reset image].freeze
      # Attributes that label an input.
      LABEL_ATTRIBUTES = %w[aria-label aria-labelledby title].freeze
      # An open element on the stack.
      Element = Struct.new(:name, :offset)

      # Output that is safe inside a script element.
      JSON_SAFE = /\.to_json\b|\A(?:json_escape|escape_javascript|j)\(/

      private

      def check_scripts(ranges)
        @parsed.tags.each do |tag|
          next unless %i[output raw_output].include?(tag.kind)
          next unless ranges.any? { |range| range.cover?(tag.offset) }
          next if JSON_SAFE.match?(tag.code)

          add_at_tag(tag, "erb-in-script", "ERB output inside a script element (use to_json)")
        end
      end

      def open_element(event)
        check_image(event) if event.name == "img"
        check_unquoted(event)
        track_form(event)
        return if event.self_closing || HtmlScanner::VOID.include?(event.name)
        return if HtmlScanner::OPTIONAL_END.include?(event.name)

        push_element(event)
      end

      def check_unquoted(event)
        event.unquoted.each do |offset|
          add_at(offset, "unquoted-attribute", "attribute value with ERB must be quoted")
        end
      end

      def push_element(event)
        @stack << Element.new(event.name, event.offset)
        raise LimitError, "element nesting exceeds #{@config.max_depth}" if @stack.length > @config.max_depth
      end

      def close_element(event)
        index = @stack.rindex { |element| element.name == event.name }
        return unless index

        @stack[(index + 1)..].each { |element| report_unclosed(element) }
        @stack = @stack[0...index]
      end

      def report_unclosed(element)
        add_at(element.offset, "unclosed-element", "#{element.name} is not closed")
      end

      def check_image(event)
        return if event.dynamic || event.attrs.key?("alt")

        add_at(event.offset, "image-alt", "img has no alt attribute")
      end

      def track_form(event)
        case event.name
        when "label"
          target = event.attrs["for"]
          @label_fors << target if target.is_a?(String)
        when "input"
          @inputs << [event, @stack.any? { |element| element.name == "label" }]
        end
      end

      def check_inputs
        @inputs.each do |event, in_label|
          next if in_label || labelled?(event)

          add_at(event.offset, "input-label", "input has no label")
        end
      end

      def labelled?(event)
        attrs = event.attrs
        return true if event.dynamic || exempt_type?(attrs["type"]) || label_attribute?(attrs)

        id = attrs["id"]
        id.is_a?(String) && id_labelled?(id)
      end

      def exempt_type?(type)
        type.is_a?(String) && NO_LABEL_TYPES.include?(type.downcase)
      end

      def label_attribute?(attrs)
        LABEL_ATTRIBUTES.any? { |name| attrs[name].is_a?(String) && !attrs[name].strip.empty? }
      end

      def id_labelled?(id)
        id.include?(Template::MASK) || @label_fors.include?(id) ||
          @label_fors.any? { |target| target.include?(Template::MASK) }
      end
    end
  end
end
