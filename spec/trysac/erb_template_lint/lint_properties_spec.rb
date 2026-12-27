# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::ErbTemplateLint, ".lint properties" do
  def build(rng, depth)
    return "t" if depth.zero?

    name = %w[div span section].sample(random: rng)
    inner = Array.new(rng.rand(0..3)) { build(rng, depth - 1) }.join
    "<#{name}>#{inner}</#{name}>"
  end

  it "accepts every balanced document and flags a document missing its last end tag" do
    rng = Random.new(7)
    50.times do
      document = build(rng, rng.rand(1..4))
      expect(described_class.lint(document)).to be_empty
      broken = document.sub(%r{</\w+>\z}, "")
      expect(described_class.lint(broken).map(&:rule)).to include("unclosed-element")
    end
  end

  it "never raises on random fragments" do
    rng = Random.new(11)
    pieces = ["<%", "%>", "<", ">", "=", "-", "#", "if", " end ", "\n", "div", "/", "\"", "'",
              "<%= ", "<% if x %>", "<% end %>", "<img ", "<script>", "<input ", "</div>"]
    300.times do
      source = Array.new(rng.rand(0..30)) { pieces[rng.rand(pieces.size)] }.join
      expect(described_class.lint(source)).to all(be_a(Trysac::ErbTemplateLint::Problem))
    end
  end
end
