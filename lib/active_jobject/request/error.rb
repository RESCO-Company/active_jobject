# frozen_string_literal: true

module ActiveJobject
  module Request
    class Error < ActiveJobject::Error
      AVAILABLE_CLASSES = {} # rubocop:disable Style/MutableConstant

      class << self
        def for_status(code)
          code = code.to_i

          AVAILABLE_CLASSES.fetch(code) do
            case code
            when 400..499 then ClientError
            when 500..599 then ServerError
            else Error
            end
          end
        end

        private

        def status(code)
          existing = AVAILABLE_CLASSES[code]
          raise ActiveJobject::Error, "HTTP Status Code #{code} was already defined. Attempted on class #{name}" unless existing.nil?

          AVAILABLE_CLASSES[code] = self
        end
      end

      def initialize(response:, status:)
        @response = response
        @status = status

        class_message = error_message_from_response || "Request Failed: Status #{status}."

        super(class_message)
      end

      def to_h
        { message:, status: @status, backtrace: backtrace }
      end

      attr_reader :response, :status

      private

      def error_message_from_response
        return nil if @response.nil? || @response.body.nil?

        begin
          JSON.parse(@response.body)['message']
        rescue JSON::ParserError => e
          puts "Body response is not a valid JSON: #{e.message}"
        end
      end
    end

    # HTTP Status Classes
    #

    # 400s
    # Fallback for any 4xx without a more specific class
    class ClientError < Error; end

    class BadRequest < ClientError
      status 400
    end

    class Unauthorized < ClientError
      status 401
    end

    class PaymentRequired < ClientError
      status 402
    end

    class Forbidden < ClientError
      status 403
    end

    class NotFound < ClientError
      status 404
    end

    class MethodNotAllowed < ClientError
      status 405
    end

    class NotAcceptable < ClientError
      status 406
    end

    class ProxyAuthenticationRequired < ClientError
      status 407
    end

    class RequestTimeout < ClientError
      status 408
    end

    class Conflict < ClientError
      status 409
    end

    class Gone < ClientError
      status 410
    end

    class LengthRequired < ClientError
      status 411
    end

    class PreconditionFailed < ClientError
      status 412
    end

    class ContentTooLarge < ClientError
      status 413
    end

    class URITooLong < ClientError
      status 414
    end

    class UnsupportedMediaType < ClientError
      status 415
    end

    class RangeNotSatisfiable < ClientError
      status 416
    end

    class ExpectationFailed < ClientError
      status 417
    end

    class ImATeapot < ClientError
      status 418
    end

    class MisdirectedRequest < ClientError
      status 421
    end

    class UnprocessableContent < ClientError
      status 422
    end
    UnprocessableEntity = UnprocessableContent

    class Locked < ClientError
      status 423
    end

    class FailedDependency < ClientError
      status 424
    end

    class TooEarly < ClientError
      status 425
    end

    class UpgradeRequired < ClientError
      status 426
    end

    class PreconditionRequired < ClientError
      status 428
    end

    class TooManyRequests < ClientError
      status 429
    end

    class RequestHeaderFieldsTooLarge < ClientError
      status 431
    end

    class UnavailableForLegalReasons < ClientError
      status 451
    end

    # 500s
    # Fallback for any 5xx without a more specific class
    class ServerError < Error; end

    class InternalServerError < ServerError
      status 500
    end

    class NotImplemented < ServerError
      status 501
    end

    class BadGateway < ServerError
      status 502
    end

    class ServiceUnavailable < ServerError
      status 503
    end

    class GatewayTimeout < ServerError
      status 504
    end

    class HTTPVersionNotSupported < ServerError
      status 505
    end

    class VariantAlsoNegotiates < ServerError
      status 506
    end

    class InsufficientStorage < ServerError
      status 507
    end

    class LoopDetected < ServerError
      status 508
    end

    class NotExtended < ServerError
      status 510
    end

    class NetworkAuthenticationRequired < ServerError
      status 511
    end
  end
end
