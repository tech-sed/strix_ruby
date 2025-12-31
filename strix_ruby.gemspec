# frozen_string_literal: true

require_relative "lib/strix_ruby/version"

Gem::Specification.new do |spec|
  spec.name = "strix_ruby"
  spec.version = StrixRuby::VERSION
  spec.authors = ["Nacho Althabe"]
  spec.email = ["nacho@tech-sed.com"]

  spec.summary = "Ruby client for the Strix Integration API"
  spec.description = "A Ruby client library for the Strix Integration API. Provides OAuth token management, " \
                     "things listing, and trail location/summary endpoints with automatic token refresh."
  spec.homepage = "https://github.com/tech-sed/strix_ruby"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/tech-sed/strix_ruby"
  spec.metadata["changelog_uri"] = "https://github.com/tech-sed/strix_ruby/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ test/ spec/ features/ .git .github appveyor Gemfile])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "faraday", "~> 2.0"
  spec.add_dependency "jwt", "~> 2.0"
end
