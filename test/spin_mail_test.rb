# frozen_string_literal: true

require "spin_mail"
require "spin_mail/dkim"

def attempt(label)
  puts "#{label}=#{yield}"
rescue ArgumentError, SpinMail::Error => e
  puts "#{label}=#{e.class}: #{e.message}"
end

def body_of(raw) = raw.split("\r\n\r\n", 2).last.to_s.unpack1("m").force_encoding("UTF-8")

at = Time.utc(2026, 12, 27, 9, 30, 0)
puts "version=#{SpinMail::VERSION}"

puts "-- text only"
message = SpinMail::Message.new(from: "Lobsters <nobody@example.com>", to: "ada@example.org", subject: "Hello",
                                text: "Hi Ada,\n.dot\n", message_id: "m1@example.com", date: at)
puts message.to_s.gsub("\r\n", "\n")
puts body_of(message.to_s).inspect
puts "same=#{message.to_s == message.to_s}"

puts "-- text and html"
message = SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "Both", text: "plain", html: "<p>rich</p>",
                                date: at)
boundary = message.to_s[/boundary="([^"]+)"/, 1].to_s
puts message.to_s.gsub(boundary, "BOUNDARY").gsub(message.message_id, "ID").gsub("\r\n", "\n")
puts "id=#{message.message_id.match?(/\A<[0-9a-f]{32}@example\.com>\z/)}"

puts "-- html only"
message = SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "Rich", html: "<p>ルビー</p>")
puts message.to_s.include?("Content-Type: text/html; charset=UTF-8\r\n")
puts body_of(message.to_s)

puts "-- names and subjects"
["Ada", "Ada Lovelace", "Lovelace, Ada", "Ada \"A\" \\ L", "\"Lovelace, Ada\"", "松本 行弘", "x <evil@example.net>", "=?UTF-8?B?eA==?="].each do |name|
  puts SpinMail::Address.parse("#{name} <ada@example.org>").to_s
end
long = "ORM のコストを払わずに、美しい SQL を書く。" * 3
message = SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: long, text: "x")
subject = message.to_s[/^Subject: .*?(?=\r\n[A-Z])/m].to_s
puts subject.gsub("\r\n", "\n")
puts "subject_round_trip=#{subject.scan(/=\?UTF-8\?B\?([^?]+)\?=/).map { |word| word[0].to_s.unpack1("m0") }.join.force_encoding("UTF-8") == long}"
puts "longest=#{message.to_s.split("\r\n").map { |line| line.length }.max.to_i <= 78}"

puts "-- replies"
ids = (1..6).map { |i| "<comment-#{i}-with-a-long-name@example.com>" }.join(" ")
message = SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "Re", text: "x", reply_to: "Mod <mod@example.com>",
                                headers: { "In-Reply-To" => "<comment-6@example.com>", "References" => ids })
puts message.to_s[/^Reply-To: .*/].to_s.chomp
puts message.to_s[/^In-Reply-To: .*?(?=\r\nMIME)/m].to_s.gsub("\r\n", "\n")

puts "-- nothing can add a header or a command"
message = SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "Hi\r\nBcc: evil@example.net", text: "x",
                                headers: { "X-Note" => "one\r\nBcc: evil@example.net" })
puts message.to_s.lines.any? { |line| line.start_with?("Bcc") }
puts message.subject
["a@example.com>\r\nRCPT TO:<evil@example.net", "a@example.com\nBcc: x@example.net", "a b@example.com", "a@", "@example.com", "", "ü@example.com",
 "a@example.com, b@example.com", "A <a@example.com\r\n>"].each do |to|
  attempt("to") { SpinMail::Message.new(from: "a@example.com", to: to, subject: "x", text: "x").to.email }
end
attempt("name") { SpinMail::Address.parse("A\r\nBcc: evil@example.net <a@example.com>").to_s }
attempt("id") { SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "x", text: "x", message_id: "a\r\nb@c").message_id }
attempt("header") { SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "x", text: "x", headers: { "A: b\r\nC" => "x" }).subject }
attempt("reserved") { SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "x", text: "x", headers: { "Bcc" => "x" }).subject }
attempt("empty") { SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "x").subject }

puts "-- deliveries"
outbox = SpinMail::TestDelivery.new
puts outbox.deliver(SpinMail::Message.new(from: "a@example.com", to: "b@example.com", subject: "Kept", text: "x", message_id: "t@example.com"))
puts outbox.messages.map { |kept| kept.subject }.inspect
attempt("host") { SpinMail::SMTP.new(host: "") && "missed" }
attempt("security") { SpinMail::SMTP.new(host: "localhost", security: :ssl) && "missed" }
attempt("password without TLS") { SpinMail::SMTP.new(host: "localhost", security: :none, user: "a", password: "b") && "missed" }

puts "-- DKIM"
pem, record = SpinMail::DKIM.generate_key(1024)
puts record.start_with?("v=DKIM1; k=rsa; p=")
dkim = SpinMail::DKIM.new(domain: "example.com", selector: "s1", key: pem)
raw = dkim.sign(SpinMail::Message.new(from: "ルビー <a@example.com>", to: "b@example.com", subject: "美しい SQL を書く" * 4,
                                      text: "こんにちは", html: "<p>hi</p>", headers: { "List-Unsubscribe" => "<https://example.com/u>" })).to_s
head, body = raw.split("\r\n\r\n", 2)
fields = head.to_s.gsub("\r\n ", " ").split("\r\n")
own = fields.shift.to_s
before, _, signed_with = own.rpartition(" b=")
puts "#{before.gsub(/bh=[^;]+/, "bh=HASH")} b=SIGNATURE"
signature = signed_with.delete(" ").unpack1("m0").to_s
signed = fields.map { |field| "#{field.split(":", 2).first.to_s.downcase}:#{field.split(":", 2).last.to_s.gsub(/ +/, " ").strip}" }
signed << "#{before} b=".sub("DKIM-Signature: ", "dkim-signature:")
key = OpenSSL::PKey::RSA.new(record.split("p=").last.to_s.unpack1("m0").to_s)
puts "body=#{own[/bh=([^;]+)/, 1] == [OpenSSL::Digest::SHA256.digest(body.to_s)].pack("m0")}"
puts "signature=#{key.verify(OpenSSL::Digest::SHA256.new, signature, signed.join("\r\n"))}"
puts "changed=#{key.verify(OpenSSL::Digest::SHA256.new, signature, signed.join("\r\n").sub("a@example.com", "e@example.com"))}"
puts "longest=#{raw.split("\r\n").map { |line| line.length }.max.to_i <= 998}"
