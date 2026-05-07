# Billetto API adapter
module Billetto
  # Custom error classes
  class Error < StandardError; end
  class ApiError < Error; end
  class AuthenticationError < Error; end
  class NotFoundError < Error; end
  class ValidationError < Error; end

  class Adapter
    include HTTParty
    base_uri "https://billetto.dk"

    def initialize(access_key_id:, access_key_secret:)
      @access_key_id = access_key_id
      @access_key_secret = access_key_secret
    end

    def fetch_events(page: 1, per_page: 20)
      response = self.class.get(
        "/api/v3/organiser/events",
        headers: headers,
        query: { page: page, per_page: per_page }
      )

      handle_response(response)
    rescue HTTParty::Error => e
      raise ApiError, "Failed to fetch events: #{e.message}"
    rescue StandardError => e
      raise ApiError, "Unexpected error: #{e.message}"
    end

    private

    attr_reader :access_key_id, :access_key_secret

    def headers
      {
        "Api-Keypair" => "#{access_key_id}:#{access_key_secret}",
        "Content-Type" => "application/json",
        "Accept" => "application/json"
      }
    end

    def handle_response(response)
      case response.code
      when 200..299
        response.parsed_response
      when 401
        raise AuthenticationError, "Invalid API credentials"
      when 404
        raise NotFoundError, "Resource not found"
      when 400..499
        message = response.parsed_response["message"] rescue response.message
        raise ValidationError, message
      else
        raise ApiError, "API returned #{response.code}: #{response.message}"
      end
    end
  end
end
