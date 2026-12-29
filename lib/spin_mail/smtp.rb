# frozen_string_literal: true
# strict: true

require "net/smtp"
require "openssl"

module SpinMail
  # Sends through a mail server (a relay) that you have an account with. TLS is required and its
  # certificate is checked, so neither the password nor a message goes to a stranger.
  #
  # security: :starttls (port 587), :tls (port 465), or :none for a server on this machine that has
  # no TLS, such as Mailpit.
  class SMTP
    def initialize(host:, port: 587, user: "", password: "", security: :starttls, helo: "localhost",
                   open_timeout: 10, read_timeout: 30)
      raise ArgumentError, "SMTP host is empty" if host.empty?
      raise ArgumentError, "security must be :starttls, :tls or :none" unless %i[starttls tls none].include?(security)
      raise ArgumentError, "a password needs TLS" if security == :none && !user.empty?

      @host = host
      @port = port
      @user = user
      @password = password
      @security = security
      @helo = helo
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    # Returns the message id once the server has taken the message. A connection lost before its
    # answer raises TemporaryError: the message may then arrive twice.
    def deliver(message)
      smtp = connect
      begin
        send_message(smtp, message)
      ensure
        quit(smtp)
      end
      message.message_id
    end

    private

    def connect
      smtp = Net::SMTP.new(@host, @port, tls: @security == :tls, starttls: @security == :starttls ? :always : false)
      smtp.open_timeout = @open_timeout
      smtp.read_timeout = @read_timeout
      if @user.empty?
        smtp.start(helo: @helo)
      else
        smtp.start(helo: @helo, user: @user, secret: @password, authtype: :plain)
      end
      smtp
    rescue Net::SMTPAuthenticationError => e
      raise RelayError, "#{@host} refused the login: #{reason(e)}"
    rescue OpenSSL::SSL::SSLError => e
      raise RelayError, "TLS with #{@host} failed: #{e.message}"
    rescue Net::ProtocolError, SystemCallError, SocketError, Timeout::Error, IOError => e
      raise RelayError, "can't use #{@host}:#{@port}: #{reason(e)}"
    end

    def send_message(smtp, message)
      smtp.send_message(message.to_s, message.from.email, message.to.email)
    rescue Net::SMTPFatalError, Net::SMTPSyntaxError => e
      # Relays also answer 5xx when the account is over its quota.
      raise TemporaryError, reason(e) if e.message.match?(/quota|rate limit/i)

      raise PermanentError, reason(e)
    rescue Net::ProtocolError, OpenSSL::SSL::SSLError, SystemCallError, Timeout::Error, IOError => e
      raise TemporaryError, reason(e)
    end

    # strict: allow an error of any class may override message
    def reason(error) = error.message.strip

    # The message is already accepted or refused, so a failed goodbye changes nothing.
    def quit(smtp)
      smtp.finish
    rescue Net::ProtocolError, OpenSSL::SSL::SSLError, SystemCallError, Timeout::Error, IOError
      nil
    end
  end
end
