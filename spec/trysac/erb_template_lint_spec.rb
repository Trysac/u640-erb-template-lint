# frozen_string_literal: true

require "spec_helper"

require "tmpdir"

RSpec.describe Trysac::ErbTemplateLint do
  let(:mod) { described_class }
  let(:config_class) { Trysac::ErbTemplateLint::Config }
  let(:limit_error) { Trysac::ErbTemplateLint::LimitError }
  let(:input_error) { Trysac::ErbTemplateLint::InputError }

  def rules(source, **)
    mod.lint(source, **).map(&:rule)
  end

  def all_rules(sources)
    sources.map { |source| rules(source) }
  end

  describe ".lint" do
    it "reports unsafe output" do
      sources = ["<%== name %>", "<%= raw(name) %>", "<%= name.html_safe %>", "<%= name %>"]
      expect(all_rules(sources)).to eq([["unsafe-output"], ["unsafe-output"], ["unsafe-output"], []])
    end

    it "reports an unclosed element with its position" do
      problem = mod.lint("<div><p>text</div>").first
      expect([problem.rule, problem.line, problem.column, problem.to_s])
        .to eq(["unclosed-element", 1, 6, "(template):1:6 unclosed-element p is not closed"])
    end

    it "reports exactly one problem for the unclosed element" do
      expect(mod.lint("<div><p>text</div>").size).to eq(1)
    end

    it "accepts optional end tags and void elements" do
      expect(["<ul><li>a<li>b</ul><br>", "<p>a<br/>b</p><hr>"].flat_map { |s| mod.lint(s) }).to be_empty
    end

    it "checks image alternatives" do
      sources = ['<img src="a.png">', '<img src="a.png" alt="">', '<img src="a.png" alt="<%= t %>">',
                 "<img src=a.png>", "<img <%= attrs %>>"]
      expect(all_rules(sources)).to eq([["image-alt"], [], [], ["image-alt"], []])
    end

    it "checks input labels" do
      sources = ['<input id="name">', '<input id="name"><label for="name">N</label>',
                 '<input aria-label="Name">', "<label>Name <input></label>", '<input type="hidden">',
                 '<input type="HIDDEN">', '<input id="x_<%= i %>">',
                 '<input id="a"><label for="b_<%= i %>">N</label>']
      expect(all_rules(sources)).to eq([["input-label"], [], [], [], [], [], [], []])
    end

    it "reports ERB in script unless it is JSON" do
      sources = ['<script>var x = "<%= name %>";</script>', "<script>var x = <%= name.to_json %>;</script>",
                 "<script><% if a %><p><% end %></script>", "<style>a { color: <%= c %>; }</style>"]
      expect(all_rules(sources)).to eq([["erb-in-script"], [], [], []])
    end

    it "reports unquoted attributes that hold ERB" do
      expect([rules("<a href=<%= url %>>").include?("unquoted-attribute"), rules("<a href=plain>x</a>")])
        .to eq([true, []])
    end

    it "accepts both sides of a conditional" do
      sources = ['<% if a %><div class="x"><% else %><div><% end %></div>',
                 "<% items.each do |i| %><li><%= i %></li><% end %>",
                 "<%= form_for x do |f| %><div><% end %>", "<%= yield %>"]
      expect(all_rules(sources)).to eq([[], [], [], []])
    end

    it "hides a rule on the next line only" do
      source = "<%# erb-lint:disable image-alt %>\n<img src=\"a.png\">\n<img src=\"b.png\">"
      expect(mod.lint(source).map(&:line)).to eq([3])
    end

    it "reports a Ruby syntax error on its line" do
      problems = mod.lint("<p>\n</p>\n<% foo( %>\n<p>after</p>\n")
      expect(problems.map { |p| [p.rule, p.line, p.column] }).to eq([["ruby-syntax", 3, 1]])
    end

    it "never runs the template" do
      Dir.mktmpdir do |dir|
        target = File.join(dir, "created.txt")
        problems = mod.lint("<% File.write(#{target.inspect}, \"x\") %>\n")
        expect([problems, File.exist?(target)]).to eq([[], false])
      end
    end

    it "ignores literals, comments and escaped tags" do
      sources = ["<%% x %>", "<!-- <p> --><!DOCTYPE html>", "<img\n  src=\"a\">"]
      expect(all_rules(sources)).to eq([[], [], ["image-alt"]])
    end

    it "applies the configuration" do
      config = config_class.new(disabled_rules: ["image-alt"])
      capped = config_class.new(max_problems: 2)
      expect([rules('<img src="a.png">', config: config), mod.lint("<img><img><img>", config: capped).size])
        .to eq([[], 2])
    end

    it "enforces its size and depth limits" do
      small = config_class.new(max_bytes: 5)
      shallow = config_class.new(max_depth: 3)
      expect { mod.lint("123456", config: small) }.to raise_error(limit_error)
      expect { mod.lint("<div>" * 5, config: shallow) }.to raise_error(limit_error)
    end

    it "raises typed errors for bad arguments" do
      expect { mod.lint(nil) }.to raise_error(input_error)
      expect { mod.lint("a", path: 1) }.to raise_error(input_error)
      expect { mod.lint("a", config: 1) }.to raise_error(Trysac::ErbTemplateLint::ConfigError)
    end

    it "rejects invalid UTF-8" do
      expect { mod.lint("\xFF".b) }.to raise_error(input_error, /UTF-8/)
    end
  end
end
