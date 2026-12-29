# frozen_string_literal: true
# strict: true

module SpinMail
  # Header values: one line, ASCII, and folded to a length every server takes.
  module Header
    WIDTH = 76
    ENCODED_BYTES = 39 # of UTF-8 in one encoded word, so "Subject: " still fits before it

    # Line breaks and other control characters become spaces, so text can't start a new header.
    def self.clean(text) = text.to_s.scrub.gsub(/[\x00-\x1f\x7f]+/, " ").strip

    # Free text, such as a subject.
    def self.text(value)
      clean = clean(value)
      return clean if clean.ascii_only? && !clean.include?("=?") && !clean.match?(/[^ ]{#{WIDTH - 10},}/)

      encode(clean)
    end

    # RFC 2047 encoded words, split between characters and never inside one.
    def self.encode(text)
      words = []
      chunk = +""
      text.each_char do |char|
        if chunk.bytesize + char.bytesize > ENCODED_BYTES
          words << word(chunk)
          chunk = +""
        end
        chunk << char
      end
      words << word(chunk) unless chunk.empty?
      words.join(" ")
    end

    def self.word(chunk) = "=?UTF-8?B?#{[chunk].pack("m0")}?="

    # "Name: value", folded at spaces.
    def self.line(name, value)
      lines = []
      current = "#{name}:"
      value.split(" ").each do |part|
        if current.length + 1 + part.length > WIDTH && current != "#{name}:"
          lines << current
          current = ""
        end
        current = "#{current} #{part}"
      end
      lines << current
      lines.join("\r\n")
    end
  end
end
