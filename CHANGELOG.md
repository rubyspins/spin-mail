# Changelog

## Unreleased

- The code says `# strict: true`: [spin-lint](https://github.com/rubyspins/spin-lint) refuses dynamic execution that isn't declared. `sig/` now covers `Header` and `Address.unquote`. The gem's behavior does not change.
- Needs Ruby 3.4 or later. Ruby 3.2 has reached the end of its life, and 3.3 does in March 2027.

## 0.1.2 (2026-12-31)

- The gem's files have no `# frozen_string_literal: true`: run Ruby with `--enable-frozen-string-literal` to freeze string literals, as Spinel does.

## 0.1.1 (2026-12-28)

- The code is formatted with [spin-lint](https://github.com/rubyspins/spin-lint). The gem's behavior does not change.

## 0.1.0

- `SpinMail::Message`: text, HTML or both, with names, a reply address, a message id and extra headers. Input can't add headers or recipients.
- `SpinMail::SMTP`: a relay over STARTTLS or TLS with a checked certificate, login and timeouts.
- `SpinMail::FileDelivery` for development and `SpinMail::TestDelivery` for tests.
- Errors that tell a queue what to do: `PermanentError`, `TemporaryError`, `RelayError`.
- `SpinMail::DKIM`, with `require "spin_mail/dkim"`.
