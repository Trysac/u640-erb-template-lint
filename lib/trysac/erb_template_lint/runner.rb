# frozen_string_literal: true

module Trysac
  module ErbTemplateLint
    # Lints files and prints the problems; used by the Rake task.
    module Runner
      # @param patterns [Array<String>, String] file glob patterns
      # @param config [Config] rules and limits
      # @param out [#puts] where the problems are printed
      # @return [Integer] 0 without problems, 1 with problems
      def self.run(patterns, config: Config.default, out: $stdout)
        files = Array(patterns).flat_map { |pattern| Dir.glob(pattern.to_s) }.uniq.sort
        failed = files.select { |path| File.file?(path) }.map { |path| lint_file(path, config, out) }
        failed.any? ? 1 : 0
      end

      # @return [Boolean] whether the file has problems
      def self.lint_file(path, config, out)
        raise LimitError, "file exceeds #{config.max_bytes} bytes" if File.size(path) > config.max_bytes

        problems = ErbTemplateLint.lint(File.binread(path), path: path, config: config)
        problems.each { |problem| out.puts(problem.to_s) }
        !problems.empty?
      rescue Error => e
        out.puts("#{path}:1:1 #{e.code} #{e.message}")
        true
      end
      private_class_method :lint_file
    end
  end
end
