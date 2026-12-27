# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::ErbTemplateLint::Text do
  it "finds the start of every line" do
    expect(described_class.line_starts("ab\ncd\n")).to eq([0, 3, 6])
  end

  it "maps offsets to 1-based line and column" do
    starts = described_class.line_starts("ab\ncd")
    positions = [0, 2, 3, 5].map { |offset| described_class.position(starts, offset) }
    expect(positions).to eq([[1, 1], [1, 3], [2, 1], [2, 3]])
  end

  it "rejects an invalid offset" do
    expect { described_class.position([0], -1) }.to raise_error(Trysac::ErbTemplateLint::InputError)
    expect { described_class.position([0], "1") }.to raise_error(Trysac::ErbTemplateLint::Error)
  end
end
