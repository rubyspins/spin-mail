# frozen_string_literal: true

require_relative "lib/spin_mail"

Gem::Specification.new do |spec|
  spec.name = "spin-mail"
  spec.version = SpinMail::VERSION
  spec.authors = ["Library Maintainers"]
  spec.summary = "Minimal CRuby and Spinel compatible Ruby library (spin-mail)."
  spec.description = "Dependency-free Ruby library verified on both CRuby and Spinel."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"

  # Explicit file list works before the first git commit and ships both require spellings.
  spec.files = [
    "LICENSE",
    "README.md",
    "spin.toml",
    "spin-mail.rb",
    "spin_mail.rb",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
    *Dir.glob("sig/**/*.rbs", base: __dir__).sort,
  ].uniq
  spec.require_paths = ["lib"]
  # rbs -I sig validate checks the signatures in sig/ (bin/verify runs it).
  spec.add_development_dependency "rbs", ">= 3.4", "< 5"
end
