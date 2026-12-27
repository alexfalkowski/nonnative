# frozen_string_literal: true

module Nonnative
  # Internal request transport shared by the HTTP client and forward proxy.
  # Its interface may change. Use {Nonnative::HTTPClient} for endpoint clients.
  class HTTPTransport
    def initialize(headers: {}, open_timeout: 60, read_timeout: 60, max_redirects: 10)
      @headers = headers
      @timeouts = { open_timeout:, read_timeout: }
      @max_redirects = max_redirects
    end

    def request(method, uri, payload = nil)
      raise ArgumentError, 'expected an HTTP or HTTPS URL' unless uri.is_a?(URI::HTTP) && uri.hostname

      headers = @headers
      @max_redirects.times do
        response = send_request(method, uri, payload, headers)
        target = redirect_target(response, method, uri)
        return response unless target

        if response.code == '303'
          method = :get
          payload = nil
          headers = headers.reject { |name, _| %w[content-length transfer-encoding].include?(name.downcase) }
        end
        uri = target
      end
      send_request(method, uri, payload, headers)
    end

    private

    def send_request(method, uri, payload, headers)
      request = Net::HTTP.const_get(method.to_s.capitalize, false).new(uri, headers)
      if payload && request.chunked?
        # A regular string body sets Content-Length even when the request is chunked.
        request.delete('Content-Length')
        request.body_stream = StringIO.new(payload)
        payload = nil
      end

      Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == 'https', max_retries: 0, ignore_eof: false, **@timeouts) do |http|
        http.request(request, payload)
      end
    end

    def redirect_target(response, method, uri)
      return unless response['location'] && redirect?(response.code, method)

      target = uri.merge(response['location'])
      target if target.is_a?(URI::HTTP) && !target.userinfo && target.origin.casecmp?(uri.origin)
    rescue URI::Error
      nil
    end

    def redirect?(code, method)
      code == '303' || (%w[301 302 307].include?(code) && %i[get head].include?(method))
    end
  end
end
