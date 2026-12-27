# frozen_string_literal: true

# Sends one message per case to the servers that integration/smtp_check starts, and prints the outcomes.
# CASES is "name:port:security:user,..."; the password is always "secret" but for the case "wrong".
require "spin_mail"

ENV.fetch("CASES").split(",").each do |entry|
  name, port, security, user = entry.split(":")
  mode = :starttls
  mode = :tls if security == "tls"
  mode = :none if security == "none"
  host = name == "other_name" ? "127.0.0.1" : "localhost"
  begin
    smtp = SpinMail::SMTP.new(host: host, port: port.to_i, user: user.to_s, password: name == "wrong" ? "bad" : "secret",
                              security: mode, open_timeout: 2, read_timeout: 1)
    message = SpinMail::Message.new(from: "Ruby Spins <news@example.com>", to: "ada@example.org", subject: "ルビー",
                                    text: ".dot\nこんにちは", html: "<p>hi</p>", message_id: "#{name}@example.com")
    puts "#{name}=sent #{smtp.deliver(message)}"
  rescue SpinMail::Error => e
    kind = "Error"
    kind = "PermanentError" if e.is_a?(SpinMail::PermanentError)
    kind = "TemporaryError" if e.is_a?(SpinMail::TemporaryError)
    kind = "RelayError" if e.is_a?(SpinMail::RelayError)
    puts "#{name}=#{kind}"
    warn "#{name}: #{e.message}"
  end
end

file = SpinMail::FileDelivery.new(ENV.fetch("MAIL_DIR"))
path = file.deliver(SpinMail::Message.new(from: "a@example.com", to: "b/../c@example.com", subject: "x", text: "x", message_id: "f@example.com"))
puts "file=#{File.dirname(path) == ENV.fetch("MAIL_DIR")} #{File.basename(path).split("_", 3).last} #{format("%o", File.stat(path).mode & 0o777)}"
