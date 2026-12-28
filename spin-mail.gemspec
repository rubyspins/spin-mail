# frozen_string_literal: true

require_relative "lib/spin_mail/version"

Gem::Specification.new do |spec|
  spec.name = "spin-mail"
  spec.version = SpinMail::VERSION
  spec.authors = ["SpinMail contributors"]
  spec.summary = "Build and send email from CRuby and Spinel native binaries"
  spec.description = "Text and HTML messages, delivery through an SMTP relay with verified TLS, .eml files for " \
                     "development, and DKIM signatures. Runs on CRuby and compiles natively with Spinel."
  spec.license = "MIT"
  spec.homepage = "https://github.com/rubyspins/spin-mail"
  spec.metadata = {
    "changelog_uri" => "https://github.com/rubyspins/spin-mail/blob/main/CHANGELOG.md",
    "source_code_uri" => "https://github.com/rubyspins/spin-mail",
"rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.3"

  spec.files = [
    "CHANGELOG.md",
    "LICENSE",
    "README.md",
    "spin.toml",
    "spin-mail.rb",
    "spin_mail.rb",
    "spin_mail/dkim.rb",
    *Dir.glob("lib/**/*.rb", base: __dir__).sort,
    *Dir.glob("sig/**/*.rbs", base: __dir__).sort
  ].uniq
  spec.require_paths = ["lib"]
  # Comes with Ruby. Spinel has its own copy.
  spec.add_dependency "net-smtp", ">= 0.5", "< 1"
  # rbs -I sig validate checks the signatures in sig/ (bin/verify runs it).
  spec.add_development_dependency "rbs", ">= 3.4", "< 5"
end
