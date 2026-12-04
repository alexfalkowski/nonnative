# frozen_string_literal: true

module Nonnative
  # An HTTP response returned by Nonnative clients for any HTTP status.
  class HTTPResponse
    # @return [Integer] HTTP status code
    attr_reader :code

    # The body keeps its original bytes. A recognized Content-Type charset sets the string's encoding.
    #
    # @return [String] response body, or an empty string when the response has no body
    attr_reader :body

    # Header names are lowercase symbols with hyphens converted to underscores. Wire names
    # containing literal underscores are omitted to keep the mapping unambiguous. Repeated values are joined
    # with commas, except for `:set_cookie`, which retains its array of values.
    #
    # @return [Hash{Symbol=>String, Array<String>}] response headers
    attr_reader :headers

    # Nonnative builds responses through {Nonnative::HTTPClient}. Direct
    # construction depends on the internal transport.
    #
    # @param response [Net::HTTPResponse] completed HTTP response
    def initialize(response)
      @code = response.code.to_i
      @body = response_body(response)
      @headers = response.to_hash.each_with_object({}) do |(name, values), headers|
        next if name.include?('_')

        key = name.tr('-', '_').to_sym
        headers[key] = key == :set_cookie ? values : values.join(', ')
      end
    end

    private

    def response_body(response)
      body = response.body.to_s
      media_types = AcceptHeaders::MediaType::Negotiator.new(response['content-type']).list
      return body unless media_types.one?

      charset = media_types.first.extensions['charset']
      charset ? body.dup.force_encoding(charset) : body
    rescue ArgumentError
      body
    end
  end
end
