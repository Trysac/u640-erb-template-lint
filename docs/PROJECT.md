# Project record

## Objective

Provide a text-only linter for ERB templates that reports unsafe output, broken HTML nesting and basic accessibility faults, with line and column.

## Scope

- In scope: the public API documented in [README.md](../README.md): `Trysac::ErbTemplateLint.lint`, `Problem`, `Config` and the Rake task `erb:lint`, documented and tested.
- Out of scope: fixing templates, HAML, Slim and colour contrast. Anything that needs dependencies or I/O without an accepted ADR.

## Timeline

| Date | Event                                                 |
| ---- | ----------------------------------------------------- |
| 2026 | Repository created from the factory utility template. |

## Effort metrics

Measured values only; a value that has not been measured stays "pending measurement".

| Metric                  | Value               |
| ----------------------- | ------------------- |
| Tokens (input / output) | 450130 / 87293      |
| Hours (human)           | pending measurement |
| Cost (USD)              | 0.6487              |
