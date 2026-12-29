# frozen_string_literal: true
# strict: true

# Builds and sends email, on CRuby and Spinel. DKIM is separate: require "spin_mail/dkim".
require_relative "spin_mail/version"
require_relative "spin_mail/errors"
require_relative "spin_mail/address"
require_relative "spin_mail/header"
require_relative "spin_mail/message"
require_relative "spin_mail/file_delivery"
require_relative "spin_mail/test_delivery"
require_relative "spin_mail/smtp"
