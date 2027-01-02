# frozen_string_literal: true

module Nonnative
  # Base configuration for a runnable unit managed by Nonnative.
  #
  # This class holds connection and timing attributes common to processes, servers and services.
  #
  # Instances of this type are typically created via {Nonnative::Configuration#process},
  # {Nonnative::Configuration#server}, or {Nonnative::Configuration#service}.
  #
  # @see Nonnative::ConfigurationProcess
  # @see Nonnative::ConfigurationServer
  # @see Nonnative::ConfigurationService
  class ConfigurationRunner
    # Default bounded lifecycle/readiness timeout for configured runners.
    DEFAULT_TIMEOUT = 1.0

    # @return [String, nil] runner name used for lookup (for example via `pool.process_by_name`)
    attr_accessor :name

    # @return [String] host to bind/connect to (defaults to `"127.0.0.1"`)
    attr_accessor :host

    # @param value [Numeric] explicit delay in seconds before lifecycle checks
    attr_writer :wait

    # @return [Array<Integer>] client-facing ports used for readiness/shutdown checks
    attr_reader :ports

    # Creates a runner configuration with defaults.
    #
    # Defaults:
    # - `host`: `"127.0.0.1"`
    # - `ports`: `[0]`
    # - `wait`: `0.1` when there are no readiness checks
    #
    # @return [void]
    def initialize
      self.host = '127.0.0.1'
      @ports = [0]
    end

    # @return [Numeric] configured delay in seconds, or the default for unchecked runners
    def wait
      @wait || 0.1
    end

    # An explicit delay applies even when it equals the default.
    #
    # @api private
    # @return [Numeric, nil] delay in seconds, or nil to begin checking immediately
    def lifecycle_wait
      return @wait if ports.any? || (respond_to?(:readiness) && readiness.any?)

      wait
    end

    # Sets the client-facing ports for this runner.
    #
    # @param value [Array<Integer>] ports to check for readiness/shutdown
    # @return [void]
    def ports=(value)
      @ports = Array(value)
    end

    # Returns the primary client-facing port.
    #
    # This preserves a single endpoint for client helpers while the public configuration contract uses {#ports}.
    #
    # @return [Integer]
    def port
      ports.first
    end
  end
end
