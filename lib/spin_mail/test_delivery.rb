# frozen_string_literal: true
# strict: true

module SpinMail
  # For tests: keeps the messages in memory.
  class TestDelivery
    attr_reader :messages

    def initialize = @messages = []

    def deliver(message)
      @messages << message
      message.message_id
    end
  end
end
