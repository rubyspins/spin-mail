# SpinMail

Build and send email from CRuby and native [Spinel](https://github.com/rubyspins/spinel) binaries.

```ruby
# Gemfile: gem "spin-mail"
require "spin_mail"

mail = SpinMail::SMTP.new(host: "smtp.example.com", user: "app", password: ENV.fetch("SMTP_PASSWORD"))

mail.deliver SpinMail::Message.new(
  from: "Bookshop <hello@example.com>",
  to: "ada@example.org",
  subject: "Your order",
  text: "It is on its way.",
  html: "<p>It is on its way.</p>" # text, html or both
)
```

Bodies are plain strings: render them with `Road::Template`, ERB or anything else. Escape what users wrote in HTML.

`Message` also takes `reply_to:`, `message_id:`, `date:` and `headers: { "References" => "<1@example.com>" }`. Each message has one recipient. To write to many people, send each their own.

## Where it goes

| | |
| --- | --- |
| `SpinMail::SMTP` | A mail service or your own relay. Port 587 with STARTTLS, or `port: 465, security: :tls` |
| `SpinMail::FileDelivery.new("tmp/mail")` | Development: one `.eml` file per message, which mail apps open |
| `SpinMail::TestDelivery.new` | Tests: look at `messages` |

All have `deliver(message)`. Write a class with that method for a service with an HTTP API.

For a local server without TLS, such as Mailpit: `SpinMail::SMTP.new(host: "localhost", port: 1025, security: :none)`. A password is never sent that way.

## When it fails

| Error | Means |
| --- | --- |
| `PermanentError` | This message will never be delivered, for example to an unknown address. Give up |
| `TemporaryError` | Try again later |
| `RelayError`, a `TemporaryError` | The server is down, its certificate is wrong or it refused the login. Pause the queue: no message is at fault |

Sending takes a second or so. Do it in a job, with [spin-jobs](https://github.com/rubyspins/spin-jobs) or [spin-kick](https://github.com/rubyspins/spin-kick). Put record ids in the job, not addresses or sign-in links. If the connection is lost before the server answers, a retry can deliver the message twice.

## DKIM

Most mail services sign for your domain. If yours doesn't:

```ruby
require "spin_mail/dkim"

private_key, dns_record = SpinMail::DKIM.generate_key # record: TXT at s1._domainkey.example.com
dkim = SpinMail::DKIM.new(domain: "example.com", selector: "s1", key: private_key)
mail.deliver(dkim.sign(message))
```

## Not included

Attachments, several recipients, addresses with non-ASCII characters, OAuth logins, and delivery straight to the recipient's server.

## Verify

```sh
SPINEL_ROOT=/path/to/spinel bin/verify        # same results on CRuby and native
PATH=/path/to/spinel/bin:$PATH integration/smtp_check # against fake mail servers with TLS
```

## License

MIT
