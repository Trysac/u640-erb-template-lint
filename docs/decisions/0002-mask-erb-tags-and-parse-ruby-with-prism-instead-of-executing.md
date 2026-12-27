# Mask ERB tags and parse Ruby with Prism instead of executing templates

Status: accepted (generated, pending human review)

## Context

A template mixes Ruby and HTML. The linter needs exact line and column, must handle conditional markup without false alarms, and must never run untrusted code.

## Decision

Replace every ERB tag by placeholder characters of the same length, keeping newlines, so HTML scanning and ERB tags share one offset space. Merge HTML and ERB control events in offset order. For Ruby blocks, keep the stack before the block and use the common prefix of all branches at `end`. Check Ruby syntax by joining the tag code into one program with Prism, which only parses. Optional-end and void elements are not pushed on the stack.

## Consequences

Positions are exact and templates are never executed. Conditional markup is never reported falsely, but an element opened in only some branches is not reported as unclosed (false negatives). A stray closing tag is ignored. Syntax errors in a tag are reported at the tag that contains the error line. Prism is part of Ruby, so the only gem dependency is rake for the task.
