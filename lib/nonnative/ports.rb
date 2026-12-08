# frozen_string_literal: true

module Nonnative
  # Performs aggregate readiness and shutdown checks for a configured runner.
  #
  # A runner is considered ready only when every configured port is open and every configured
  # HTTP/gRPC readiness probe reports ready, and stopped only when every configured port is closed.
  #
  # @see Nonnative::Port
  class Ports
    # @param runner [#host, #ports, #timeout] runner configuration providing connection details
    # @yieldreturn [Boolean] whether startup should keep waiting for readiness
    def initialize(runner, &running)
      @runner = runner
      @running = running
      @ports = runner.ports.map { |port| Nonnative::Port.new(runner, port) }
      @readiness = readiness_probes
    end

    # Returns whether all configured ports become connectable and all configured HTTP/gRPC readiness
    # probes report ready before their timeouts elapse. The optional block must also allow startup
    # to proceed after the probes finish, including when there are no probes.
    #
    # @return [Boolean]
    def open?
      return false unless ports.all? { |port| port.open?(&running) }
      return false unless readiness.all? { |probe| probe.ready?(&running) }
      return true unless running

      running.call
    end

    # Returns whether all configured ports become non-connectable before their timeouts elapse.
    #
    # @return [Boolean]
    def closed?
      ports.all?(&:closed?)
    end

    # Returns the checked endpoints for lifecycle diagnostics.
    #
    # @return [String]
    def endpoints
      ports.map(&:endpoint).join(', ')
    end

    # Returns endpoint and log context for lifecycle errors.
    #
    # @return [String]
    def description
      details = []
      details << "readiness: #{readiness.map(&:endpoint).join(', ')}" if readiness.any?
      log = runner.log if runner.respond_to?(:log)
      details << "log: #{log}" if log

      details.empty? ? endpoints : "#{endpoints} (#{details.join('; ')})"
    end

    private

    attr_reader :ports, :readiness, :runner, :running

    def readiness_probes
      return [] unless runner.respond_to?(:readiness)

      runner.readiness.map { |check| readiness_probe(check) }
    end

    def readiness_probe(check)
      case check.kind
      when 'http'
        Nonnative::HTTPProbe.new(runner, check)
      when 'grpc'
        Nonnative::GRPCProbe.new(runner, check)
      end
    end
  end
end
