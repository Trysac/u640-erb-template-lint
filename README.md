# erb-template-lint

Linter for ERB templates that finds unsafe output, broken HTML nesting and basic accessibility faults, with line and column. It works on text only: no template is executed and no web framework is loaded.

## Install

The package is not published. Install it from the repository:

```ruby
# Gemfile
gem "u640-erb-template-lint", git: "https://github.com/Trysac/u640-erb-template-lint"
```

## Usage

```ruby
require "trysac/erb_template_lint"

problems = Trysac::ErbTemplateLint.lint("<%== name %>\n<img src=\"a.png\">", path: "show.html.erb")
puts problems
```

Output:

```text
show.html.erb:1:1 unsafe-output output is not HTML-escaped
show.html.erb:2:1 image-alt img has no alt attribute
```

### Rake task

Add to the `Rakefile`. `rake erb:lint` prints `path:line:column rule message` and exits with code 1 when there are problems.

```ruby
require "trysac/erb_template_lint/rake_task"

Trysac::ErbTemplateLint::RakeTask.new(patterns: ["app/views/**/*.erb"])
```

## Public API

- `Trysac::ErbTemplateLint.lint(source, path:, config:)` returns an array of `Problem`.
- `Problem` describes one finding: path, line, column, rule and message.
- `Config` sets the limits: `max_bytes` (default 1 MiB), `max_depth` (default 256) and `max_problems` (default 1000).
- Errors derive from `Error` and carry a stable `code`. `InputError` is raised for invalid UTF-8. `LimitError` is raised when a size or nesting limit is exceeded. A problem count above `max_problems` truncates the result.
- Messages are cut to 200 characters.

## Rules

| Rule | Finds |
|---|---|
| `unsafe-output` | `<%== %>`, `raw(...)`, `.html_safe` |
| `unclosed-element` | an element never closed (optional-end and void elements are fine) |
| `image-alt` | `img` without `alt` |
| `input-label` | `input` with no label, `aria-label` or enclosing `label` (not hidden) |
| `erb-in-script` | ERB output inside `script` that is not `to_json` |
| `unquoted-attribute` | an unquoted attribute value that holds ERB |
| `ruby-syntax` | a Ruby syntax error in a tag (parsed with Prism, never run) |

`<%# erb-lint:disable image-alt %>` hides that rule on the next line only. Both branches of `if`/`else` are accepted.

The linter is heuristic. Fixing templates, HAML, Slim and colour contrast are not supported.

See [docs/SECURITY.md](docs/SECURITY.md) for the threat model and limits.

## How to verify

```sh
bundle install
bundle exec rspec
ruby scripts/check.rb
```
