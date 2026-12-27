@acceptance @manual @clear
Feature: Servers
  Start configured servers and expose observability endpoints.

  Scenario Outline: TCP servers respond when configured <source>
    Given I configure the system <source> with servers
    And I start the system
    When I send a message with the tcp client to the servers
    Then I should receive a TCP "Hello World!" response

    Examples:
      | source           |
      | programmatically |

    @config
    Examples:
      | source                |
      | through configuration |

  Scenario: HTTP servers return hello responses
    Given I configure the system programmatically with servers
    And I start the system
    When I send a message with the HTTP client to the servers
    Then I should receive an HTTP "Hello World!" response

  Scenario: HTTP clients read UTF-8 bodies with quoted Content-Type parameters
    Given I configure the system programmatically with servers
    And I start the system
    When I request a response with quoted Content-Type parameters
    Then I should receive an HTTP "Café" response

  Scenario: HTTP clients preserve the response bytes for an unknown charset
    Given I configure the system programmatically with servers
    And I start the system
    When I request "/unknown-charset" with the HTTP client
    Then I should receive the original bytes for the unknown charset

  Scenario Outline: <method> requests to /hello return an empty body
    Given I configure the system programmatically with servers
    And I start the system
    When I request the greeting using <method>
    Then I should receive an HTTP response with an empty body and status 200

    Examples:
      | method  |
      | HEAD    |
      | OPTIONS |

  Scenario: HTTP clients follow same-origin redirects by default
    Given I configure the system programmatically with servers
    And I start the system
    When I request a same-origin redirect with the HTTP client
    Then I should receive an HTTP "Hello World!" response

  Scenario: HTTP clients respect a redirect limit of zero
    Given I configure the system programmatically with servers
    And I start the system
    When I request a same-origin redirect with a limit of zero
    Then I should see a redirect with location "/hello"

  Scenario: HTTP clients do not follow redirects to another origin
    Given I configure the system programmatically with servers
    And I start the system
    When I request a redirect to another origin
    Then I should see a redirect with location "http://localhost:4567/hello"

  Scenario Outline: HTTP clients follow a 303 after a POST using <header>
    Given I configure the system programmatically with servers
    And I start the system
    When I post "hello" with "<header>" set to "<value>" to an endpoint that returns 303
    Then the redirect target should receive a GET with an empty body and no framing headers

    Examples:
      | header            | value   |
      | Content-Length    | 5       |
      | Transfer-Encoding | chunked |

  Scenario: HTTP clients return a redirect whose location is malformed
    Given I configure the system programmatically with servers
    And I start the system
    When I request "/malformed-redirect" with the HTTP client
    Then I should see a redirect with location "/bad path"

  Scenario: HTTP clients preserve Basic URL credentials across a same-origin redirect
    Given I configure the system programmatically with servers
    And I have an HTTP client with Basic credentials in its base URL
    And I start the system
    When I follow a redirect with the URL credentials
    Then the redirect target should receive Basic credentials "reader:p@ss+word"

  Scenario: An explicit bearer token takes precedence over URL credentials on a same-origin redirect
    Given I configure the system programmatically with servers
    And I have an HTTP client with Basic credentials in its base URL
    And I start the system
    When I follow a redirect with an explicit bearer token
    Then the redirect target should receive the explicit bearer token

  Scenario: An HTTP client can retry after the server resets the connection
    Given I configure the system programmatically with servers
    And I start the system
    And the HTTP server will reset the first request
    When I request the endpoint with two attempts
    Then I should receive an HTTP "Hello World!" response

  Scenario: HTTP clients reject a response shorter than its Content-Length
    Given I configure the system programmatically with servers
    And I start the system
    And the HTTP server will truncate the first response
    When I request the endpoint without retries
    Then the HTTP request should raise EOFError

  Scenario: An HTTP client can retry after a truncated response
    Given I configure the system programmatically with servers
    And I start the system
    And the HTTP server will truncate the first response
    When I request the endpoint with two attempts
    Then I should receive an HTTP "Hello World!" response

  Scenario: HTTP response headers distinguish cookies from custom fields
    Given I configure the system programmatically with servers
    And I start the system
    When I request "/response-metadata" with the HTTP client
    Then the response headers should preserve both cookies and omit literal underscore fields

  Scenario: HTTP routes survive a server restart
    Given I configure the system programmatically with a composed HTTP server
    When I request the root and mounted routes before and after a restart
    Then both runs should return "Hello World!" at the root and "Mounted World!" at the mount
    And the port "4567" should be reusable

  Scenario: HTTP servers reject empty mount maps
    Given I configure the system programmatically with an empty HTTP server
    When I attempt to start the system
    Then starting the system should raise an error containing "HTTP server requires at least one service mount"

  Scenario: HTTP servers return not found for unknown routes
    Given I configure the system programmatically with servers
    And I start the system
    When I send a not found message with the HTTP client to the servers
    Then I should receive an HTTP not found response

  Scenario: HTTP PATCH returns not found for unknown routes
    Given I configure the system programmatically with servers
    And I start the system
    When I send a not found PATCH message with the HTTP client to the servers
    Then I should receive an HTTP not found response

  Scenario: gRPC servers greet clients
    Given I configure the system programmatically with servers
    And I start the system
    When I send a message with the gRPC client to the servers
    Then I should receive a gRPC "Hello World!" response

  Scenario: gRPC handlers survive a server restart
    Given I configure the system programmatically with a composed gRPC server
    When I request a greeting and check the health of "test" before and after a restart
    Then both runs should greet me with "Hello World!" and report serving
    And the port "9002" should be reusable

  Scenario: gRPC servers reject empty handler lists
    Given I configure the system programmatically with an empty gRPC server
    When I attempt to start the system
    Then starting the system should raise an error containing "gRPC server requires at least one service handler"

  Scenario: The health endpoint reports the servers as healthy
    Given I configure the system programmatically with servers
    And I start the system
    When I send a message with the tcp client to the servers
    Then I should receive a TCP "Hello World!" response
    And I should see "test" as healthy

  Scenario: The health endpoint reports service unavailable as unhealthy
    Given I configure the system programmatically with servers
    And I start the system
    When the health endpoint reports service unavailable
    Then I should see "test" as unhealthy

  Scenario: The unhealthy step waits for a 503 identifying the service
    Given I configure the system programmatically with servers
    And I start the system
    When the health endpoint returns these responses in order
      | 503 | redis       |
      | 200 | postgres ok |
      | 503 | POSTGRES    |
    Then I should see "Postgres" as unhealthy
    And the health endpoint should have returned the final response

  Scenario: The healthy step waits for a 200 without a service failure
    Given I configure the system programmatically with servers
    And I start the system
    When the health endpoint returns these responses in order
      | 200 | POSTGRES unavailable |
      | 503 | redis                |
      | 200 | Service Unavailable  |
      | 200 | ok                   |
    Then I should see "Postgres" as healthy
    And the health endpoint should have returned the final response

  Scenario: The observability client bounds an unresponsive health check by its own read timeout
    Given I configure the system programmatically with an unresponsive health server
    And I start the system
    When I request health from the unresponsive health server with a 1 second read timeout
    Then requesting health should raise a timeout error within 1.5 seconds

  Scenario Outline: The <endpoint> endpoint responds successfully
    Given I configure the system programmatically with servers
    And I start the system
    When I send a "<endpoint>" request
    Then I should receive a successful "<endpoint>" response

    Examples:
      | endpoint  |
      | liveness  |
      | readiness |
      | metrics   |

  Scenario: Server runners can be looked up by name
    Given I configure the system programmatically with servers
    And I start the system
    When I look up the server runner "tcp_server_1"
    Then I should find the server runner "tcp_server_1"

  @proxy @contract
  Scenario: Custom proxy kinds can be registered
    When I register a custom proxy kind
    Then the custom proxy kind should resolve to the custom proxy

  @proxy @contract
  Scenario: Unknown proxy kinds are rejected
    When I try to resolve proxy kind "missing"
    Then resolving the proxy kind should fail with an argument error containing "Unsupported proxy kind 'missing'"
