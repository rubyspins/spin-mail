# Changelog

## 0.1.0

- `SpinMail::Message`: text, HTML or both, with names, a reply address, a message id and extra headers. Input can't add headers or recipients.
- `SpinMail::SMTP`: a relay over STARTTLS or TLS with a checked certificate, login and timeouts.
- `SpinMail::FileDelivery` for development and `SpinMail::TestDelivery` for tests.
- Errors that tell a queue what to do: `PermanentError`, `TemporaryError`, `RelayError`.
- `SpinMail::DKIM`, with `require "spin_mail/dkim"`.
