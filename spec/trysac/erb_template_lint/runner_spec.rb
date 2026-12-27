# frozen_string_literal: true

require "spec_helper"

require "tmpdir"
require "stringio"

RSpec.describe Trysac::ErbTemplateLint::Runner do
  it "returns 0 and prints nothing for clean templates" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "a.erb"), "<p><%= name %></p>")
      out = StringIO.new
      expect(described_class.run([File.join(dir, "*.erb")], out: out)).to eq(0)
      expect(out.string).to eq("")
    end
  end

  it "prints problems and returns 1" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, "a.erb")
      File.write(path, "<%== name %>")
      out = StringIO.new
      expect(described_class.run(File.join(dir, "*.erb"), out: out)).to eq(1)
      expect(out.string).to eq("#{path}:1:1 unsafe-output output is not HTML-escaped\n")
    end
  end

  it "reports files that break a limit" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, "big.erb")
      File.write(path, "0123456789")
      out = StringIO.new
      config = Trysac::ErbTemplateLint::Config.new(max_bytes: 5)
      expect(described_class.run([File.join(dir, "*.erb")], config: config, out: out)).to eq(1)
      expect(out.string).to include("#{path}:1:1 limit_exceeded")
    end
  end
end
