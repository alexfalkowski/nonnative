# frozen_string_literal: true

module Nonnative
  # Runtime runner that manages an OS-level child process.
  #
  # A process runner:
  # - spawns a child process using the configured command and environment,
  # - applies an explicit `wait` or a fallback delay when no readiness checks exist, and
  # - participates in TCP readiness/shutdown checks plus optional HTTP/gRPC readiness probes
  #   orchestrated by {Nonnative::Pool}.
  #
  # The underlying configuration is a {Nonnative::ConfigurationProcess}.
  #
  # @see Nonnative::ConfigurationProcess
  # @see Nonnative::Pool
  class Process < Runner
    # @param service [Nonnative::ConfigurationProcess] process configuration
    def initialize(service)
      super

      @timeout = Nonnative::Timeout.new(service.timeout)
    end

    # @return [GetProcessMem, nil] memory reader for the current process lifecycle
    attr_reader :memory

    # Spawns the configured process if it is not already running.
    #
    # @raise [Nonnative::Error] if a local endpoint is already listening before launch
    # @return [Array<(Integer, Boolean)>]
    #   a tuple of:
    #   - the spawned process id (pid)
    #   - whether the process appears to still be running (non-blocking wait result)
    def start
      unless process_exists?
        @pid = nil
        check_available_ports
        process_spawn
        # Keep memory reads bound to the child spawned for this lifecycle.
        @memory = GetProcessMem.new(pid)
        wait_start
      end

      # Retain the reaped status for this lifecycle so startup diagnostics can report it.
      status = ::Process.waitpid2(pid, ::Process::WNOHANG)
      @status = status&.last
      [pid, status.nil?]
    end

    # Stops the process if it is running.
    #
    # The process is signalled using the configured signal (defaults to `INT` when not set).
    # If it does not exit before the configured timeout, it is killed and the returned success value
    # is `false`; {Nonnative.stop} reports that outcome as a {Nonnative::StopError}.
    #
    # @return [Array<(Integer, Boolean)>]
    #   a tuple of:
    #   - the pid that was stopped (or `nil` if the process was never started)
    #   - whether the process exited before the configured timeout
    def stop
      stopped = true

      if process_exists?
        process_kill
        stopped = wait_stop != false
        force_stop unless stopped
      end

      [pid, stopped]
    ensure
      @memory = nil
    end

    # Describes how the process terminated when it exited before becoming ready.
    #
    # Returns `nil` while the process is still running, so callers can distinguish an early exit
    # from a live process that merely missed its readiness window. The check is non-blocking and
    # reuses the status captured during {#start} when available.
    #
    # @return [String, nil] termination detail (exit status or terminating signal), or `nil`
    def termination
      status = captured_status
      return if status.nil?

      terminated_description(status)
    rescue Errno::ECHILD, Errno::ESRCH
      nil
    end

    # Checks whether the child is running and retains its status if it exited.
    #
    # @api private
    # @return [Boolean]
    def running?
      !pid.nil? && captured_status.nil?
    rescue Errno::ECHILD, Errno::ESRCH
      false
    end

    protected

    def wait_stop
      timeout.perform do
        ::Process.waitpid2(pid)
      end
    end

    private

    attr_reader :pid, :timeout

    def check_available_ports
      ports = (service.ports | service.readiness.map(&:port)) - [0]
      return if ports.empty?
      return if service.timeout.to_f.zero?

      checked = timeout.perform do
        next true unless local_host?

        ports.each { |port| Nonnative::Port.new(service, port).check_available! }
      end
      raise Nonnative::Error, "Timed out checking available ports on #{service.host}" unless checked
    end

    def local_host?
      begin
        address = Addrinfo.ip(service.host)
      rescue SocketError
        # The child may register its hostname during startup. Let readiness handle resolution.
        return false
      end

      address = address.ipv6_to_ipv4 if address.ipv6_v4mapped?
      return true if address.ipv4_loopback? || address.ipv6_loopback?
      return true if %w[0.0.0.0 ::].include?(address.ip_address)

      Socket.ip_address_list.any? { |local| local.ip_address == address.ip_address }
    end

    def captured_status
      return @status unless @status.nil?
      return if pid.nil?

      # A probe timeout must not interrupt us between reaping the child and saving its status.
      Thread.handle_interrupt(Exception => :never) do
        @status = ::Process.waitpid2(pid, ::Process::WNOHANG)&.last
      end
    end

    def terminated_description(status)
      return "process exited before readiness with exit status #{status.exitstatus}" if status.exited?
      return "process exited before readiness after being killed by signal #{signal_description(status.termsig)}" if status.signaled?

      "process exited before readiness (#{status})"
    end

    def signal_description(signal)
      name = Signal.signame(signal)
      name ? "SIG#{name} (#{signal})" : signal.to_s
    end

    def process_kill
      signal = Signal.list[service.signal || 'INT'] || Signal.list['INT']
      ::Process.kill(signal, pid)
    end

    def force_stop
      ::Process.kill('KILL', pid)
      # Reap even when the graceful timeout is zero or nil. The waiter can finish after the join expires.
      ::Process.detach(pid).join(ConfigurationRunner::DEFAULT_TIMEOUT)
    rescue Errno::ESRCH, Errno::ECHILD
      true
    end

    def process_spawn
      environment = service.environment.to_h
      environment = environment.transform_keys(&:to_s).transform_values(&:to_s)

      command = service.command.call
      executable, *arguments = command
      executable = [executable, executable] if command.is_a?(Array)

      logger = Nonnative.logger
      @pid = spawn(environment, executable, *arguments, %i[out err] => [service.log, 'a'])
      @status = nil
      logger.info "started '#{Array(command).join(' ')}' with pid '#{pid}'"
    end

    def process_exists?
      return false if pid.nil? || @status

      signal = Signal.list['EXIT']
      ::Process.kill(signal, pid)
      true
    rescue Errno::ESRCH
      false
    end
  end
end
