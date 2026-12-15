# frozen_string_literal: true

# Optional Dependency since the default engine is Net/HTTP
require 'oauth2' if Gem::Specification.find_all_by_name('oauth2').any?

module ActiveJobject
  module Request
    module Engine
      class OAuth2 < ActiveJobject::Request::Engine::Base
        class << self
          # Make a HTTP GET request.
          #
          # @raise [ActiveJobject::Request::Error] error class related with the request.
          #
          # @return [OAuth2::Response] the response from the request
          #
          # @see OAuth2::Client#request
          def get(site:, headers: {}, params: {})
            request(:get, site, headers:, params:)
          end

          # Make a HTTP POST request.
          #
          # @raise [ActiveJobject::Request::Error] error class related with the request.
          #
          # @return [OAuth2::Response] the response from the request
          #
          # @see OAuth2::Client#request
          def post(site:, headers: {}, params: {}, body: nil)
            request(:post, site, headers:, params:, body:)
          end

          # Make a HTTP PUT request.
          #
          # @raise [ActiveJobject::Request::Error] error class related with the request.
          #
          # @return [OAuth2::Response] the response from the request
          #
          # @see OAuth2::Client#request
          def put(site:, headers: {}, params: {}, body: nil)
            request(:put, site, headers:, params:, body:)
          end

          # Make a HTTP PATCH request.
          #
          # @raise [ActiveJobject::Request::Error] error class related with the request.
          #
          # @return [OAuth2::Response] the response from the request
          #
          # @see OAuth2::Client#request
          def patch(site:, headers: {}, params: {}, body: nil)
            request(:patch, site, headers:, params:, body:)
          end

          # Make a HTTP DELETE request.
          #
          # @raise [ActiveJobject::Request::Error] error class related with the request.
          #
          # @return [OAuth2::Response] the response from the request
          #
          # @see OAuth2::Client#request
          def delete(site:, headers: {}, params: {})
            request(:delete, site, headers:, params:)
          end

          private

          def request(verb, site, **)
            host, path = deconstruct_uri(site)

            authorization_strategy.call(site: host).public_send(verb, path, **)
          rescue ::OAuth2::Error => e
            # caller(2) skips this method and the public verb method,
            # so the backtrace starts at the code that called `get`/`post`/etc.
            raise build_error(e, caller(2))
          end

          def build_error(error, backtrace)
            status = error.response&.status

            error_class(status).new(response: error.response, status:).tap do |http_error|
              http_error.set_backtrace(backtrace)
            end
          end

          def deconstruct_uri(uri)
            default_port = (uri.scheme == 'https' && uri.port == 443) || (uri.scheme == 'http' && uri.port == 80)
            host_with_scheme = default_port ? "#{uri.scheme}://#{uri.host}/" : "#{uri.scheme}://#{uri.host}:#{uri.port}/"
            path = uri.query.nil? ? uri.path : "#{uri.path}?#{uri.query}"

            [host_with_scheme, path]
          end
        end
      end
    end
  end
end
