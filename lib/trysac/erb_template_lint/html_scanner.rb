# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Reads the opening and closing tags of HTML whose ERB tags were masked.
    module HtmlScanner
      # Elements without an end tag.
      VOID = %w[area base br col embed hr img input link meta param source track wbr].freeze
      # Elements whose end tag may be left out.
      OPTIONAL_END = %w[li dt dd tr td th thead tbody tfoot option optgroup colgroup caption rp rt].freeze
      # Elements whose content is raw text.
      RAW_TEXT = %w[script style].freeze
      # A tag found in the HTML, or a flow marker added by the analyzer.
      Event = Struct.new(:type, :name, :offset, :attrs, :dynamic, :unquoted, :self_closing, keyword_init: true)
      # The events and the offset ranges of script contents.
      Result = Data.define(:events, :scripts)

      # A closing tag.
      CLOSE_RE = %r{\G</([A-Za-z][^\s>/]*)\s*>}
      # The start of an opening tag.
      OPEN_RE = /\G<([A-Za-z][A-Za-z0-9:-]*)/
      # White space.
      SPACE_RE = /\G\s*/
      # An attribute name.
      NAME_RE = %r{\G[^\s=>/"']+}
      # A quoted attribute value.
      VALUE_RE = /\G(?:"([^"]*)"|'([^']*)')/
      # An unquoted attribute value.
      BARE_RE = /\G[^\s>]+/

      # @param masked [String] HTML with ERB tags masked
      # @return [Result] opening and closing tag events and the script content ranges
      def self.scan(masked)
        events = []
        scripts = []
        pos = 0
        while (index = masked.index("<", pos))
          pos = step(masked, index, events, scripts)
        end
        Result.new(events: events.freeze, scripts: scripts.freeze)
      end

      # @return [Integer] where scanning continues
      def self.step(masked, index, events, scripts)
        skipped = skip_markup(masked, index)
        return skipped if skipped

        if (match = CLOSE_RE.match(masked, index))
          events << Event.new(type: :close, name: match[1].downcase, offset: index)
          match.end(0)
        elsif (match = OPEN_RE.match(masked, index))
          open_tag(masked, match, events, scripts)
        else
          index + 1
        end
      end

      # @return [Integer, nil] the offset after a comment or declaration, nil for other markup
      def self.skip_markup(masked, index)
        if masked[index, 4] == "<!--"
          skip_to(masked, "-->", index + 4, 3)
        elsif ["!", "?"].include?(masked[index + 1])
          skip_to(masked, ">", index + 2, 1)
        end
      end

      # @return [Integer] the offset after the marker, or the end of the text
      def self.skip_to(masked, marker, from, width)
        found = masked.index(marker, from)
        found ? found + width : masked.length
      end

      # @return [Integer] where scanning continues after an opening tag
      def self.open_tag(masked, match, events, scripts)
        name = match[1].downcase
        parsed = parse_attributes(masked, match.end(0))
        return masked.length unless parsed

        events << Event.new(type: :open, name: name, offset: match.begin(0),
                            **parsed.slice(:attrs, :dynamic, :unquoted, :self_closing))
        return parsed[:pos] if parsed[:self_closing] || !RAW_TEXT.include?(name)

        raw_text(masked, name, parsed[:pos], scripts)
      end

      # @return [Integer] the offset of the end tag of a raw text element, or the end of the text
      def self.raw_text(masked, name, from, scripts)
        close = masked.index(%r{</#{name}}i, from)
        scripts << (from...(close || masked.length)) if name == "script"
        close || masked.length
      end

      # @return [Hash, nil] the attributes and the end of the tag, nil for a tag that never ends
      def self.parse_attributes(masked, start)
        state = { attrs: {}, dynamic: false, unquoted: [] }
        pos = start
        loop do
          pos = SPACE_RE.match(masked, pos).end(0)
          char = masked[pos]
          return nil if char.nil?
          return state.merge(pos: pos + 1, self_closing: false) if char == ">"
          return state.merge(pos: pos + 2, self_closing: true) if masked[pos, 2] == "/>"

          pos = attribute(masked, pos, state)
        end
      end

      # @return [Integer] the offset after one attribute
      def self.attribute(masked, pos, state)
        name_match = NAME_RE.match(masked, pos)
        return pos + 1 unless name_match

        name = name_match[0].downcase
        state[:dynamic] = true if name.include?(Template::MASK)
        pos = SPACE_RE.match(masked, name_match.end(0)).end(0)
        return store(state, name, true, pos) unless masked[pos] == "="

        value(masked, SPACE_RE.match(masked, pos + 1).end(0), name, state)
      end

      # @return [Integer] the offset after an attribute value
      def self.value(masked, pos, name, state)
        if (quoted = VALUE_RE.match(masked, pos))
          return store(state, name, quoted[1] || quoted[2], quoted.end(0))
        end

        bare = BARE_RE.match(masked, pos)
        return pos unless bare

        state[:unquoted] << pos if bare[0].include?(Template::MASK)
        store(state, name, bare[0], bare.end(0))
      end

      # @return [Integer] pos, after storing the attribute
      def self.store(state, name, value, pos)
        state[:attrs][name] = value
        pos
      end

      private_class_method :step, :skip_markup, :skip_to, :open_tag, :raw_text, :parse_attributes, :attribute, :value,
                           :store
    end
  end
end
