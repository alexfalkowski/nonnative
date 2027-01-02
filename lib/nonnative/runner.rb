# frozen_string_literal: true

module Nonnative
  # Base runtime wrapper for a configured runnable unit.
  #
  # A runner wraps a configuration object (a subclass of {Nonnative::ConfigurationRunner}) and
  # exposes lifecycle behavior via specialized subclasses:
  #
  # - {Nonnative::Process} for OS-level child processes
  # - {Nonnative::Server} for in-process Ruby servers (threads)
  # - {Nonnative::Service} for externally managed dependencies with optional readiness/proxying
  #
  # @see Nonnative::Process
  # @see Nonnative::Server
  # @see Nonnative::Service
  class Runner
    # @param service [Nonnative::ConfigurationRunner] runner configuration
    def initialize(service)
      @service = service
    end

    # Returns the configured runner name.
    #
    # @return [String, nil]
    def name
      service.name
    end

    # Describes how the runner terminated before becoming ready, for lifecycle diagnostics.
    #
    # Base runners report nothing; {Nonnative::Process} overrides this to describe an early exit.
    #
    # @return [String, nil]
    def termination
      nil
    end

    protected

    # Returns the underlying configuration object.
    #
    # @return [Nonnative::ConfigurationRunner]
    attr_reader :service

    # Applies any startup delay before readiness checks.
    #
    # @return [void]
    def wait_start
      interval = service.lifecycle_wait
      sleep interval if interval
    end

    # Applies any shutdown delay before port checks.
    #
    # @return [void]
    def wait_stop
      interval = service.lifecycle_wait
      sleep interval if interval
    end
  end
end
