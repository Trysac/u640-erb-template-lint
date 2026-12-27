# frozen_string_literal: true

require_relative "erb_template_lint/version"
require_relative "erb_template_lint/blank_input_error"
require_relative "erb_template_lint/text"

# The namespace of the Trysac factory's Ruby libraries.
module Trysac
  # Linter for ERB templates that finds unsafe output, broken HTML nesting and basic accessibility faults, with line and column
  module ErbTemplateLint
  end
end
