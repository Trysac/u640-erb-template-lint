# frozen_string_literal: true

require "spec_helper"

require "rake"
require "stringio"

RSpec.describe "README examples" do
  let(:blocks) do
    File.read(File.expand_path("../../../README.md", __dir__)).scan(/```ruby\n(.*?)```/m).flatten
  end

  it "has Ruby blocks" do
    expect(blocks).not_to be_empty
  end

  it "runs every Ruby block as written" do
    runner = lambda do
      blocks.each { |code| Rake.with_application(Rake::Application.new) { Object.new.instance_eval(code) } }
    end
    expect(&runner).to output(a_kind_of(String)).to_stdout
  end
end
