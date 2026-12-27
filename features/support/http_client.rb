# frozen_string_literal: true

module Nonnative
  module Features
    class HTTPClient < Nonnative::HTTPClient
      def fetch(pathname, timeout:, **)
        request(:get, pathname, read_timeout: timeout, open_timeout: timeout, **)
      end

      def fetch_with_retry(pathname)
        with_retry(2, 0) { fetch(pathname, timeout: 1) }
      end

      def post_for_redirect(body, headers:)
        post('see-other', body, headers:, read_timeout: 1, open_timeout: 1)
      end

      def hello_get
        with_retry(1, 1) do
          headers = Nonnative::Header.http_user_agent('test 1.0').merge({ content_type: :json, accept: :json })

          get('hello', { headers:, read_timeout: 1, open_timeout: 1 })
        end
      end

      def response_metadata
        with_retry(1, 1) do
          get('response-metadata', { read_timeout: 1, open_timeout: 1 })
        end
      end

      def mounted_get
        with_retry(1, 1) do
          get('mounted/hello', { headers: { content_type: :json, accept: :json }, read_timeout: 1, open_timeout: 1 })
        end
      end

      def hello_post
        with_retry(1, 1) do
          headers = Nonnative::Header.auth_basic('test:test').merge({ content_type: :json, accept: :json })

          post('hello', 'Hello World!', { headers:, read_timeout: 1, open_timeout: 1 })
        end
      end

      def hello_put
        with_retry(1, 1) do
          headers = Nonnative::Header.auth_bearer('token').merge({ content_type: :json, accept: :json })

          put('hello', 'Hello World!', { headers:, read_timeout: 1, open_timeout: 1 })
        end
      end

      def hello_patch
        with_retry(1, 1) do
          headers = Nonnative::Header.http_user_agent('test 1.0').merge({ content_type: :json, accept: :json })

          patch('hello', 'Hello World!', { headers:, read_timeout: 1, open_timeout: 1 })
        end
      end

      def patch_not_found
        with_retry(1, 1) do
          patch('notfound', 'Hello World!', { headers: { content_type: :json, accept: :json }, read_timeout: 1, open_timeout: 1 })
        end
      end

      def hello_delete
        with_retry(1, 1) do
          delete('hello', { headers: { content_type: :json, accept: :json }, read_timeout: 1, open_timeout: 1 })
        end
      end

      def hello_head
        with_retry(1, 1) do
          head('hello', { read_timeout: 1, open_timeout: 1 })
        end
      end

      def hello_options
        with_retry(1, 1) do
          options('hello', { read_timeout: 1, open_timeout: 1 })
        end
      end

      def inspect_head
        with_retry(1, 1) do
          head('inspect', { read_timeout: 1, open_timeout: 1 })
        end
      end

      def response_metadata_options
        with_retry(1, 1) do
          options('response-metadata', { read_timeout: 1, open_timeout: 1 })
        end
      end

      def inspect_request(verb, body, content_type:)
        with_retry(1, 1) do
          request(verb.to_sym, 'inspect', body, headers: inspect_headers(verb, content_type), read_timeout: 1, open_timeout: 1)
        end
      end

      def inspect_request_with_proxy_credentials(verb)
        with_retry(1, 1) do
          headers = {
            authorization: 'Bearer app-token',
            proxy_authorization: 'Basic proxy-secret',
            content_type: :json,
            accept: :json
          }

          request(verb.to_sym, 'inspect', 'Hello World!', headers:, read_timeout: 1, open_timeout: 1)
        end
      end

      def inspect_request_with_hop_by_hop_headers
        with_retry(1, 1) do
          headers = {
            'Connection' => 'X-Connection-Scoped',
            'X-Connection-Scoped' => 'not-for-upstream',
            'Keep-Alive' => 'timeout=5',
            'TE' => 'trailers',
            'Trailer' => 'X-Trailer',
            'Transfer-Encoding' => 'chunked',
            'Upgrade' => 'websocket',
            'Content-Type' => 'application/json'
          }
          post('inspect', 'Hello World!', headers:, read_timeout: 1, open_timeout: 1)
        end
      end

      def raw_path(path)
        socket = TCPSocket.open('127.0.0.1', URI(host).port)
        socket.write("GET #{path} HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n")
        socket.read
      ensure
        socket&.close
      end

      def not_found
        with_retry(1, 1) do
          get('non-existent', { headers: { content_type: :json, accept: :json }, read_timeout: 1, open_timeout: 1 })
        end
      end

      private

      def inspect_headers(verb, content_type)
        headers = { content_type:, accept: :json }

        case verb.to_sym
        when :post
          Nonnative::Header.auth_basic('test:test').merge(headers)
        when :put, :delete
          Nonnative::Header.auth_bearer('token').merge(headers)
        when :patch
          Nonnative::Header.http_user_agent('test 1.0').merge(headers)
        else
          headers
        end
      end
    end
  end
end
