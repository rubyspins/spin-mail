# frozen_string_literal: true
# strict: true

require "openssl"
require_relative "../spin_mail"

module SpinMail
  # DKIM signatures (RFC 6376, rsa-sha256, relaxed/relaxed). Only needed when your relay doesn't
  # sign for your domain itself.
  class DKIM
    # Listed once more than they occur, so that adding a second one on the way breaks the signature.
    SEALED = %w[from to cc reply-to subject date message-id mime-version content-type content-transfer-encoding].freeze

    # A new key: [private key as PEM, value of the TXT record at SELECTOR._domainkey.DOMAIN].
    def self.generate_key(bits = 2048)
      key = OpenSSL::PKey::RSA.new(bits)
      lines = [key.to_der].pack("m48")
      ["-----BEGIN RSA PRIVATE KEY-----\n#{lines}-----END RSA PRIVATE KEY-----\n",
       "v=DKIM1; k=rsa; p=#{[key.public_key.to_der].pack("m0")}"]
    end

    def initialize(domain:, selector:, key:)
      @domain = domain
      @selector = selector
      @key = OpenSSL::PKey::RSA.new(key)
    end

    # Signs all headers and the body. Returns the message.
    def sign(message)
      # strict: allow a field is a [name, value] pair, and a list of lists has no typed form
      names = message.fields.map { |field| field[0].downcase } + SEALED
      hash = [OpenSSL::Digest::SHA256.digest(canonical_body(message.body))].pack("m0")
      unsigned = "v=1; a=rsa-sha256; c=relaxed/relaxed; d=#{@domain}; s=#{@selector};\r\n " \
                 "h=#{names.join(":\r\n ")};\r\n bh=#{hash};\r\n b="
      lines = message.fields.map { |field| canonical_header(field[0], field[1]) }
      lines << canonical_header("dkim-signature", unsigned)
      signature = @key.sign(OpenSSL::Digest.new("SHA256"), lines.join("\r\n"))
      message.signature = unsigned + [signature].pack("m54").chomp.gsub("\n", "\r\n ")
      message
    end

    private

    def canonical_header(name, value) = "#{name.downcase}:#{value.gsub(/[ \t\r\n]+/, " ").strip}"

    # Our bodies are base64 and MIME lines, but this follows the RFC for any text.
    def canonical_body(body)
      lines = body.split("\r\n").map { |line| line.gsub(/[ \t]+/, " ").sub(/ \z/, "") }
      lines.pop while !lines.empty? && lines.last.to_s.empty?
      lines.empty? ? "" : "#{lines.join("\r\n")}\r\n"
    end
  end
end
