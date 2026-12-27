# frozen_string_literal: true

require "spec_helper"

require "tmpdir"
require "stringio"
require "open3"
require "rbconfig"
require "rake"
require "trysac/erb_template_lint/rake_task"

RSpec.describe Trysac::ErbTemplateLint::RakeTask do
  let(:lib) { File.expand_path("../../../lib", __dir__) }

  def invoke(dir, out)
    Rake.with_application(Rake::Application.new) do
      described_class.new(patterns: [File.join(dir, "*.erb")], out: out)
      Rake::Task["erb:lint"].invoke
    end
  end

  it "passes in process on a clean template" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "a.erb"), "<p>ok</p>")
      out = StringIO.new
      invoke(dir, out)
      expect(out.string).to eq("")
    end
  end

  it "exits with 1 in process when there are problems" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "a.erb"), "<%== x %>")
      out = StringIO.new
      expect { invoke(dir, out) }.to raise_error(SystemExit) { |error| expect(error.status).to eq(1) }
      expect(out.string).to include(":1:1 unsafe-output")
    end
  end

  it "runs as a separate process and ends with code 1" do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, "app/views"))
      File.write(File.join(dir, "app/views/a.erb"), "<%== x %>\n")
      File.write(File.join(dir, "Rakefile"),
                 "require \"trysac/erb_template_lint/rake_task\"\nTrysac::ErbTemplateLint::RakeTask.new\n")
      args = [RbConfig.ruby, "-I", lib, "-e", "require 'rake'; Rake.application.run", "erb:lint"]
      stdout, _stderr, status = Open3.capture3(*args, chdir: dir)
      expect([status.exitstatus, stdout.include?("app/views/a.erb:1:1 unsafe-output")]).to eq([1, true])
    end
  end
end
