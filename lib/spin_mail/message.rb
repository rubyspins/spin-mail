# frozen_string_literal: true
# strict: true

require "securerandom"
require "time"

module SpinMail
  # One email to one person. It is built once: to_s gives the same bytes every time.
  class Message
    # Set through their own arguments, or by us.
    RESERVED = %w[from to cc bcc reply-to subject date message-id mime-version content-type
                  content-transfer-encoding dkim-signature].freeze

    attr_reader :from, :to, :subject, :message_id, :fields, :body
    # Set by SpinMail::DKIM#sign. Empty without DKIM.
    attr_accessor :signature

    # headers holds extra ones, such as { "References" => "<a@example.com>" }.
    def initialize(from:, to:, subject:, text: "", html: "", reply_to: "", message_id: "",
                   headers: {}, date: Time.now)
      raise ArgumentError, "a message needs text or html" if text.empty? && html.empty?

      @from = Address.parse(from)
      @to = Address.parse(to)
      @subject = Header.clean(subject)
      @message_id = message_id_for(message_id)
      @signature = ""
      @fields = [["From", @from.to_s], ["To", @to.to_s]]
      @fields << ["Reply-To", Address.parse(reply_to).to_s] unless reply_to.empty?
      @fields << ["Subject", Header.text(subject)]
      @fields << ["Date", date.getutc.rfc2822]
      @fields << ["Message-ID", @message_id]
      headers.each { |name, value| add_header(name.to_s, value.to_s) }
      @fields << ["MIME-Version", "1.0"]
      @body = build_body(text, html)
    end

    # The whole message, with CRLF line ends.
    def to_s
      head = @fields.map { |field| Header.line(field[0], field[1]) }
      head.unshift("DKIM-Signature: #{@signature}") unless @signature.empty?
      "#{head.join("\r\n")}\r\n\r\n#{@body}"
    end

    private

    def message_id_for(given)
      return "<#{SecureRandom.hex(16)}@#{@from.domain}>" if given.empty?

      id = given.delete_prefix("<").delete_suffix(">")
      raise ArgumentError, "bad message id: #{given.inspect}" unless id.match?(/\A[!-;=?A-~]{1,200}@[!-;=?A-~]{1,253}\z/)

      "<#{id}>"
    end

    def add_header(name, value)
      raise ArgumentError, "bad header name: #{name.inspect}" unless name.match?(/\A[A-Za-z0-9-]+\z/)
      raise ArgumentError, "#{name} can't be set in headers:" if RESERVED.include?(name.downcase)

      clean = Header.clean(value)
      @fields << [name, clean.ascii_only? ? clean : Header.encode(clean)]
    end

    def build_body(text, html)
      return single("text/html", html) if text.empty?
      return single("text/plain", text) if html.empty?

      boundary = "sp_#{SecureRandom.hex(12)}"
      @fields << ["Content-Type", "multipart/alternative; boundary=\"#{boundary}\""]
      "--#{boundary}\r\n#{part("text/plain", text)}--#{boundary}\r\n#{part("text/html", html)}--#{boundary}--\r\n"
    end

    def single(type, content)
      @fields << ["Content-Type", "#{type}; charset=UTF-8"]
      @fields << %w[Content-Transfer-Encoding base64]
      encoded(content)
    end

    def part(type, content) = "Content-Type: #{type}; charset=UTF-8\r\nContent-Transfer-Encoding: base64\r\n\r\n#{encoded(content)}"

    # Base64 keeps any text safe on the way: no line too long, no leading dot to escape.
    def encoded(content)
      lines = content.scrub.gsub(/\r\n|\r|\n/, "\r\n")
      [lines].pack("m57").gsub("\n", "\r\n")
    end
  end
end
