# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- ERB template linter with rules unsafe-output, unclosed-element, image-alt, input-label, erb-in-script, unquoted-attribute and ruby-syntax, exact line and column, configurable limits and the Rake task `erb:lint`.
- Initial project structure from the factory utility template.

### Fixed

- `ruby-syntax` now parses with Prism, as documented, instead of compiling the code.
