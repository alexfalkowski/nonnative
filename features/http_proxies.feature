@acceptance @proxy @manual @clear
Feature: HTTP proxies
  Proxy HTTP requests through local and configured proxy servers.

  Scenario Outline: The local HTTP proxy forwards <verb> requests with <content type> bodies
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send a "<verb>" request with content type "<content type>" and body "<body>" to the local HTTP proxy server
    Then the upstream should receive a "<verb>" request with content type "<content type>" and body "<body>"

    Examples:
      | verb   | content type                                     | body                          |
      | POST   | application/json                                 | Hello World!                  |
      | PUT    | application/json                                 | Hello World!                  |
      | PATCH  | application/json                                 | Hello World!                  |
      | DELETE | application/json                                 | Hello World!                  |
      | POST   | application/x-www-form-urlencoded; charset=UTF-8 | tag=a+b&tag=c%20d&path=%2f%2B |
      | POST   | application/x-www-form-urlencoded                |                               |

  Scenario: The local HTTP proxy preserves not found responses
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send a not found message to the local HTTP proxy server
    Then I should receive an HTTP not found response

  Scenario: The local HTTP proxy follows a same-origin upstream redirect
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I request a same-origin redirect through the local HTTP proxy server
    Then I should receive an HTTP "Hello World!" response

  Scenario: The local HTTP proxy does not forward proxy credentials
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send a "POST" request with proxy credentials to the local HTTP proxy server
    Then I should receive request details without proxy credentials from the local HTTP proxy server

  Scenario: The local HTTP proxy does not forward hop-by-hop request headers
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send hop-by-hop request headers to the local HTTP proxy server
    Then the local HTTP proxy server should not forward hop-by-hop request headers

  Scenario: The local HTTP proxy preserves safe upstream response headers
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I request response metadata through the local HTTP proxy server
    Then I should receive preserved response metadata from the local HTTP proxy server

  Scenario: The local HTTP proxy forwards HEAD requests as HEAD
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send a HEAD request to the local HTTP proxy server
    Then I should receive a successful response from the local HTTP proxy server

  Scenario: The local HTTP proxy requests identity encoding when an upstream ignores a range
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I request a byte range from "/report" through the local HTTP proxy
    Then I should receive the full unencoded report

  Scenario: The local HTTP proxy rejects a body that remains encoded after a range request
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I request a byte range from "/report?force_gzip=1" through the local HTTP proxy
    Then I should receive a clean bad gateway response

  Scenario: The local HTTP proxy rejects a truncated upstream response
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    And the HTTP server will truncate the first response
    When I request the endpoint through the local HTTP proxy server
    Then I should receive a clean bad gateway response

  Scenario: The local HTTP proxy returns a clean gateway error for an unreachable upstream
    Given I configure the system programmatically with an unreachable HTTP proxy server
    And I start the system
    When I send a request to the unreachable HTTP proxy server
    Then I should receive a clean bad gateway response

  Scenario: The local HTTP proxy bounds an unresponsive upstream with its default timeout
    Given I configure the system programmatically with an unresponsive HTTP proxy server
    And I start the system
    When I send a request to the unresponsive HTTP proxy server
    Then I should receive a clean gateway timeout response

  Scenario: The local HTTP proxy allows an unresponsive upstream timeout to be overridden
    Given I configure the system programmatically with a short-timeout HTTP proxy server
    And I start the system
    When I send a request with a short client timeout to the unresponsive HTTP proxy server
    Then I should receive a clean gateway timeout response

  Scenario: The local HTTP proxy forwards a percent-encoded UTF-8 path
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send a percent-encoded UTF-8 path to the local HTTP proxy server
    Then the local HTTP proxy server should forward the percent-encoded UTF-8 path

  Scenario: The local HTTP proxy forwards a raw bracket path
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I send a raw bracket path to the local HTTP proxy server
    Then the local HTTP proxy server should forward the raw bracket path

  Scenario: The local HTTP proxy preserves safe upstream response headers for OPTIONS requests
    Given I configure the system programmatically with a local HTTP proxy server
    And I start the system
    When I request response metadata with an OPTIONS request through the local HTTP proxy server
    Then I should receive preserved response metadata from the local HTTP proxy server

  @config
  Scenario: The configured HTTP proxy returns a successful response
    Given I configure the system through configuration with servers
    And I start the system
    When I send a successful message to the HTTP proxy server
    Then I should receive a successful response from the HTTP proxy server
