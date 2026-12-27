# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::ErbTemplateLint::Text do
  def naive(source, offset)
    prefix = source[0, offset]
    [prefix.count("\n") + 1, offset - (prefix.rindex("\n") || -1)]
  end

  describe ".position" do
    it "agrees with a naive line and column count" do
      rng = Random.new(42)
      alphabet = ["a", "b", "\n", " ", "\u00e9", "<"]
      200.times do
        source = Array.new(rng.rand(0..40)) { alphabet[rng.rand(alphabet.size)] }.join
        starts = described_class.line_starts(source)
        actual = (0..source.length).map { |offset| described_class.position(starts, offset) }
        expect(actual).to eq((0..source.length).map { |offset| naive(source, offset) })
      end
    end
  end
end
