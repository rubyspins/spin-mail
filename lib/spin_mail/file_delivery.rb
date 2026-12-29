# frozen_string_literal: true
# strict: true

require "fileutils"
require "securerandom"

module SpinMail
  # For development: writes each message to an .eml file, which mail apps open. Only the current
  # user can read the files, because they may hold sign-in links.
  class FileDelivery
    def initialize(dir) = @dir = dir

    # Returns the file's path.
    def deliver(message)
      FileUtils.mkdir_p(@dir)
      to = message.to.email.gsub(/[^A-Za-z0-9._@-]/, "_")
      path = File.join(@dir, "#{Time.now.utc.strftime("%Y%m%dT%H%M%S")}_#{SecureRandom.hex(4)}_#{to}.eml")
      File.open(path, "wb", 0o600) { |file| file.write(message.to_s) }
      path
    end
  end
end
