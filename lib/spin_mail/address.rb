# frozen_string_literal: true
# strict: true

module SpinMail
  # "a@example.com" or "Name <a@example.com>". The address must be ASCII and hold no spaces, line
  # breaks or brackets, so it can't add SMTP commands or headers.
  # The error does not repeat the address: queues and logs keep error messages.
  class Address
    PLAIN = %r{\A[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]{1,64}@[A-Za-z0-9](?:[A-Za-z0-9.-]{0,251}[A-Za-z0-9])?\z}

    attr_reader :name, :email

    def self.parse(text)
      value = text.to_s.strip
      open = value.rindex("<")
      return new(value) if open.nil? || !value.end_with?(">")

      new(value[(open + 1)...-1].to_s, unquote(value[0, open].to_s.strip))
    end

    def self.unquote(name)
      return name unless name.length >= 2 && name.start_with?("\"") && name.end_with?("\"")

      name[1...-1].to_s.gsub(/\\(.)/) { ::Regexp.last_match(1).to_s }
    end

    def initialize(email, name = "")
      raise InvalidAddress, "not an email address" unless PLAIN.match?(email)

      @email = email
      @name = Header.clean(name)
    end

    def domain = @email.split("@").last.to_s

    # The form for a header, with the name quoted or encoded when it needs to be.
    def to_s
      return @email if @name.empty?

      "#{shown_name} <#{@email}>"
    end

    private

    def shown_name
      return Header.encode(@name) unless @name.ascii_only? && !@name.include?("=?")
      return @name if @name.match?(%r{\A[A-Za-z0-9 !#$%&'*+/=?^_`{|}~-]+\z})

      "\"#{@name.gsub(/["\\]/) { |char| "\\#{char}" }}\""
    end
  end
end
