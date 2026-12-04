# frozen_string_literal: true

module Nonnative
  # Base class for HTTP endpoint clients, such as {Nonnative::Observability}.
  #
  # The protected verb helpers take a path resolved against the base URL. POST,
  # PUT, and PATCH take an encoded string body. Every helper returns an
  # {Nonnative::HTTPResponse}, including for HTTP error statuses. Network errors
  # propagate to the caller. The helpers accept these request options:
  #
  # - `:headers`: HTTP header names as strings or symbols. Symbol names such as
  #   `:user_agent` become hyphenated header names. Use full media types or
  #   `:json` for `Accept` and `Content-Type`.
  # - `:open_timeout`, `:read_timeout`: connection and read timeouts in seconds.
  #   A supplied read timeout also bounds the full operation, including redirects.
  # - `:max_redirects`: follow up to this many same-origin redirects (default 10).
  #   Set it to 0 to receive the original response. GET and HEAD follow 301, 302,
  #   and 307. A 303 is followed with GET.
  #
  # Requests are sent once per hop. Use {#with_retry} to explicitly retry a block
  # on timeouts or premature connection closure.
  class HTTPClient
    # URL credentials supply HTTP Basic authentication unless a request sets its own Authorization header.
    #
    # @param host [String] base HTTP or HTTPS URL
    def initialize(host)
      @host = host
    end

    protected

    # @param tries [Integer] total number of attempts
    # @param wait [Numeric] base interval between attempts in seconds
    # @return [Object] the block result
    def with_retry(tries, wait, &)
      Retriable.retriable(tries: tries, base_interval: wait, on: [::Timeout::Error, EOFError, Errno::ECONNRESET, Errno::EPIPE], &)
    end

    def get(pathname, opts = {})
      request(:get, pathname, **opts)
    end

    def post(pathname, payload, opts = {})
      request(:post, pathname, payload, **opts)
    end

    def delete(pathname, opts = {})
      request(:delete, pathname, **opts)
    end

    def put(pathname, payload, opts = {})
      request(:put, pathname, payload, **opts)
    end

    def patch(pathname, payload, opts = {})
      request(:patch, pathname, payload, **opts)
    end

    def head(pathname, opts = {})
      request(:head, pathname, **opts)
    end

    def options(pathname, opts = {})
      request(:options, pathname, **opts)
    end

    # Sends an HTTP request with the options documented on {Nonnative::HTTPClient}.
    #
    # @param method [Symbol] lowercase HTTP verb, such as `:delete`
    # @param pathname [String] path resolved against the base URL
    # @param payload [String, nil] encoded request body
    # @param opts [Hash] request options
    # @return [Nonnative::HTTPResponse]
    def request(method, pathname, payload = nil, **opts)
      uri = URI.join(host, pathname)
      headers = normalize_headers(opts.fetch(:headers, {}))
      if uri.user
        credentials = URI.decode_uri_component("#{uri.user}:#{uri.password}")
        headers['authorization'] ||= Header.auth_basic(credentials).fetch(:authorization)
        uri.user = nil
      end
      transport = HTTPTransport.new(**opts, headers:)
      response = ::Timeout.timeout(opts[:read_timeout]) do
        transport.request(method, uri, payload)
      end

      HTTPResponse.new(response)
    end

    private

    attr_reader :host

    def normalize_headers(headers)
      headers.to_h do |name, value|
        key = name.is_a?(Symbol) ? name.to_s.tr('_', '-') : name
        key = key.downcase
        value = 'application/json' if %w[accept content-type].include?(key) && value == :json
        [key, value.to_s]
      end
    end
  end
end
