# frozen_string_literal: true
# strict: true

module SpinMail
  class Error < StandardError; end

  # This message can never be delivered as it is. Don't try again.
  class PermanentError < Error; end

  # Try again later.
  class TemporaryError < Error; end

  # The mail server is unreachable, untrusted or refuses our login. No message is at fault, so a
  # queue should pause instead of counting an attempt against each message.
  class RelayError < TemporaryError; end

  # Not an email address we can send to or from.
  class InvalidAddress < PermanentError; end
end
