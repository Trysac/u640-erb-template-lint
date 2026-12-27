# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::ErbTemplateLint::Config do
  let(:error_class) { Trysac::ErbTemplateLint::Error }

  it "has safe defaults" do
    config = described_class.default
    expect([config.disabled_rules, config.enabled?("image-alt")]).to eq([[], true])
  end

  it "disables known rules" do
    config = described_class.new(disabled_rules: ["image-alt"])
    expect(config.enabled?("image-alt")).to be(false)
  end

  it "rejects unknown rules with a stable code" do
    expect { described_class.new(disabled_rules: ["nope"]) }
      .to raise_error(Trysac::ErbTemplateLint::ConfigError) { |e| expect(e.code).to eq("invalid_config") }
  end

  it "rejects bad limits" do
    expect { described_class.new(max_bytes: 0) }.to raise_error(Trysac::ErbTemplateLint::ConfigError)
    expect { described_class.new(max_depth: "3") }.to raise_error(error_class)
  end

  it "gives every error a code and a short message" do
    error = error_class.new("x" * 500)
    codes = [Trysac::ErbTemplateLint::InputError.new.code, Trysac::ErbTemplateLint::LimitError.new.code]
    expect([error.message.length, error.code, codes]).to eq([200, "error", %w[invalid_input limit_exceeded]])
  end

  it "formats a problem as path:line:column rule message" do
    problem = Trysac::ErbTemplateLint::Problem.new(path: "a.erb", line: 2, column: 3, rule: "image-alt", message: "m")
    expect(problem.to_s).to eq("a.erb:2:3 image-alt m")
  end
end
