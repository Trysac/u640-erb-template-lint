# Architecture

`Trysac::ErbTemplateLint.lint(source, path:, config:)` returns an array of `Problem`.

1. `Template` finds ERB tags (`<%= %>`, `<%== %>`, `<% %>`, `<%# %>`, `<%- -%>`) and builds a masked copy of the source in which every tag character except newlines is replaced by one placeholder character. Offsets are therefore identical in both texts, and `Text` converts them to line and column.
2. `HtmlScanner` reads opening and closing tags and attributes from the masked text. Script and style contents are raw text.
3. `Analyzer` merges HTML events with ERB control events (`if`, `else`, `end`, `do` blocks) in offset order. A block frame remembers the element stack before it; at `end` the stack becomes the common prefix of its branches, so conditional parts never cause false alarms.
4. Ruby code is joined into one program (lines preserved) and parsed with Prism; it is never evaluated.

`Runner` and `RakeTask` lint files and print `path:line:column rule message`. Limits (bytes, nesting depth, problems) raise `LimitError` or truncate the result. Every error derives from `Error` and has a stable `code`.
