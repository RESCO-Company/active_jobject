# frozen_string_literal: true

module ActiveJobject
  class Base
    include ActiveJobject::Request

    def initialize(**)
      parse(self, **)
    end

    class << self
      attr_writer :_site, :_ignored_keys

      def _site
        if defined?(@_site)
          @_site
        elsif superclass.respond_to?(:_site)
          superclass._site
        end
      end

      alias site _site
      alias site= _site=

      def _ignored_keys
        if instance_variable_defined?(:@_ignored_keys)
          @_ignored_keys
        elsif superclass.respond_to?(:_ignored_keys)
          superclass._ignored_keys
        else
          []
        end
      end

      alias ignored_keys _ignored_keys
      alias ignored_keys= _ignored_keys=

      def uri
        _site.is_a?(URI) ? _site : URI(_site)
      end
    end

    def uri = self.class.uri

    def to_h(symbolize_keys: true)
      instance_variables.to_h do |var|
        key = var.to_s.delete('@')
        key = key.to_sym if symbolize_keys

        [key, serialize_value(instance_variable_get(var), symbolize_keys:)]
      end
    end

    private

    def serialize_value(value, symbolize_keys:)
      case value
      when ActiveJobject::Base then value.to_h(symbolize_keys:)
      when Array then value.map { |v| serialize_value(v, symbolize_keys:) }
      when Hash then value.transform_values { |v| serialize_value(v, symbolize_keys:) }
      else value
      end
    end
  end
end
