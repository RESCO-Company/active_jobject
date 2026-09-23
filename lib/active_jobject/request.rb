# frozen_string_literal: true

module ActiveJobject
  module Request
    include ActiveJobject::Parser

    class UnsupportedFormat < ActiveJobject::Error; end

    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      include ActiveJobject::Parser

      def engine=(engine)
        @engine = engine
      end

      def engine
        if instance_variable_defined?(:@engine)
          @engine
        elsif superclass.respond_to?(:engine)
          superclass.engine
        else
          ActiveJobject::Request::Engine::NetHttp
        end
      end

      def default_headers=(headers)
        @default_headers = headers
      end

      def default_headers
        if instance_variable_defined?(:@default_headers)
          @default_headers
        elsif superclass.respond_to?(:default_headers)
          superclass.default_headers
        else
          {}
        end
      end

      private

      def get(endpoint:, headers: {}, params: {})
        merged_headers = default_headers.merge(headers)
        response = engine.get(site: uri + endpoint, headers: merged_headers, params:)

        build_response(JSON.parse(response.body))
      end

      def post(endpoint:, headers: {}, params: {}, body: nil)
        merged_headers = default_headers.merge(headers)
        response = engine.post(site: uri + endpoint, headers: merged_headers, params:, body:)

        build_response(JSON.parse(response.body))
      end

      def put(endpoint:, headers: {}, params: {}, body: nil)
        merged_headers = default_headers.merge(headers)
        response = engine.put(site: uri + endpoint, headers: merged_headers, params:, body:)

        build_response(JSON.parse(response.body))
      end

      def patch(endpoint:, headers: {}, params: {}, body: nil)
        merged_headers = default_headers.merge(headers)
        response = engine.patch(site: uri + endpoint, headers: merged_headers, params:, body:)

        build_response(JSON.parse(response.body))
      end

      def delete(endpoint:, headers: {}, params: {})
        merged_headers = default_headers.merge(headers)
        response = engine.delete(site: uri + endpoint, headers: merged_headers, params:)

        build_response(JSON.parse(response.body))
      end

      def build_response(json)
        if json.is_a?(Hash)
          parse(new, **json)
        elsif json.is_a?(Array)
          ActiveJobject::Collection.new(json.map { |res| parse(new, **res) })
        else
          raise UnsupportedFormat "HTTP response not supported. (#{json.class})"
        end
      end
    end

    private

    def get(endpoint:, headers: {}, params: {}) = self.class.get(endpoint:, headers:, params:)

    def post(endpoint:, headers: {}, params: {}, body: nil) = self.class.post(endpoint:, headers:, params:, body:)

    def put(endpoint:, headers: {}, params: {}, body: nil) = self.class.put(endpoint:, headers:, params:, body:)

    def patch(endpoint:, headers: {}, params: {}, body: nil) = self.class.patch(endpoint:, headers:, params:, body:)

    def delete(endpoint:, headers: {}, params: {}, body: nil) = self.class.delete(endpoint:, headers:, params:, body:)

    def error_class(status)
      case status
      when 404
        ActiveJobject::Request::NotFound
      when 500
        ActiveJobject::Request::ServerError
      else
        ActiveJobject::Request::Error
      end
    end
  end
end
