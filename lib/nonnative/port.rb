# frozen_string_literal: true

module Nonnative
  # Performs TCP port readiness/shutdown checks for a configured runner.
  #
  # Nonnative uses this to decide whether a process/server port is ready after start, and whether it
  # has shut down after stop. The checks repeatedly attempt to open a TCP connection to `process.host`
  # and the configured `port` until either:
  #
  # - the expected condition is met, or
  # - the configured timeout elapses (in which case the method returns `false`)
  #
  # The `process` argument is a runner configuration object (e.g. {Nonnative::ConfigurationProcess}
  # or {Nonnative::ConfigurationServer}) that responds to `host` and `timeout`.
  #
  # @see Nonnative::Pool for how these checks are orchestrated during start/stop
  class Port
    POLL_INTERVAL = 0.01

    # @param process [#host, #timeout] runner configuration providing connection details
    # @param port [Integer] port to check
    def initialize(process, port = process.port)
      @process = process
      @port = port
      @timeout = Nonnative::Timeout.new(process.timeout)
    end

    # Checks once before spawning, within the process startup timeout.
    #
    # @api private
    # @raise [Nonnative::Error] if a listener already accepts connections
    def check_available!
      open_socket
      raise Nonnative::Error, "#{endpoint} is already in use"
    rescue Errno::ECONNREFUSED
      nil
    end

    # Returns whether the configured host/port becomes connectable before the timeout elapses.
    #
    # Retries common connection errors until the port opens, the block declines the next attempt,
    # or the timeout elapses.
    #
    # @yieldreturn [Boolean] whether to continue with the connection attempt
    # @return [Boolean] `true` if the port opened in time; otherwise `false`
    def open?
      Nonnative.logger.info "checking if port '#{port}' is open on host '#{process.host}'"

      # A local server may only need one thread switch to bind its listener.
      interval = 0.001
      timeout.perform do
        next false if block_given? && !yield

        open_socket
        true
      rescue Errno::ECONNREFUSED, Errno::EHOSTUNREACH
        sleep interval
        interval = [interval * 2, POLL_INTERVAL].min
        retry
      end
    end

    # Returns whether the configured host/port becomes non-connectable before the timeout elapses.
    #
    # This method treats a successful connection as “not closed yet” and keeps retrying until it
    # observes connection failure (returns `true`) or the timeout elapses (returns `false`).
    #
    # @return [Boolean] `true` if the port closed in time; otherwise `false`
    def closed?
      Nonnative.logger.info "checking if port '#{port}' is closed on host '#{process.host}'"

      timeout.perform do
        open_socket
        raise Nonnative::Error
      rescue Nonnative::Error
        sleep POLL_INTERVAL
        retry
      rescue Errno::ECONNREFUSED, Errno::EHOSTUNREACH, Errno::ECONNRESET
        true
      end
    end

    # Returns a human-readable endpoint for lifecycle diagnostics.
    #
    # @return [String]
    def endpoint
      "#{process.host}:#{port}"
    end

    private

    attr_reader :process, :port, :timeout

    def open_socket
      TCPSocket.new(process.host, port).close
    end
  end
end
