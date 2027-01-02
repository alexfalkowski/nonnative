@benchmark @slow @clear
Feature: Benchmark
  Allows us to check that start and stop complete in adequate time

  @config
  @manual
  Scenario: Start the system within an adequate time
    Given I configure the system through configuration with processes
    Then starting the system should happen within an adequate time

  @config
  Scenario: Stop the system within an adequate time
    Given I configure the system through configuration with processes
    When I start the system
    Then stopping the system should happen within an adequate time

  @manual
  Scenario: Repeated server lifecycles finish without fixed delays
    Given I configure the system programmatically with a composed HTTP server
    When I start and stop the server 5 times
    Then the server lifecycles should finish within 0.45 seconds

  @manual
  Scenario: An explicit server wait still applies on startup and shutdown
    Given I configure the system programmatically with a composed HTTP server
    And I set the server wait to 0.1 seconds
    When I measure server startup and shutdown
    Then startup and shutdown should each take at least 0.1 seconds

  @manual
  Scenario: A server without readiness checks keeps its default wait
    Given I configure the system programmatically with a composed HTTP server
    And the server has no readiness ports
    When I measure server startup and shutdown
    Then startup and shutdown should each take at least 0.1 seconds

  @manual
  Scenario: Startup fails when a server exits before readiness
    Given I configure the system programmatically with a no op server
    When I attempt to start the system
    Then starting the system should raise an error
    And starting the system should raise an error containing "though did not respond in time"
    And starting the system should raise an error containing "server thread exited before readiness"

  @manual
  Scenario: Start nonnative with a server that raises before readiness reports the exception
    Given I configure the system programmatically with a server that raises before readiness
    When I attempt to start the system
    Then starting the system should raise an error
    And starting the system should raise an error containing "StandardError: boom on perform_start"

  @manual
  Scenario: Startup failure rolls back previously started runners
    Given I configure the system programmatically with a start error server
    When I attempt to start the system
    Then starting the system should raise an error
    And the port '14002' should be closed

  @manual
  Scenario: Start nonnative with a fast exiting process will rollback the process
    Given I configure the system programmatically with a fast exiting process
    When I attempt to start the system
    Then starting the system should raise an error
    And starting the system should raise an error containing "exit status 23"
    And the port '14006' should be closed

  @manual
  Scenario: Start nonnative with a signal terminated process reports the signal
    Given I configure the system programmatically with a signal terminated process
    When I attempt to start the system
    Then starting the system should raise an error
    And starting the system should raise an error containing "SIGKILL"
    And the port '14007' should be closed

  Scenario: Stop nonnative with a long stopping time server will error
    Given I configure the system programmatically with a no stop server
    When I start the system
    And I attempt to stop the system
    Then stopping the system should raise an error
    And stopping the system should raise an error containing "though did not respond in time"

  Scenario: Shutdown continues after a runner fails to stop
    Given I configure the system programmatically with a stop error server
    When I start the system
    And I attempt to stop the system
    Then stopping the system should raise an error
    And the port '14005' should be closed
