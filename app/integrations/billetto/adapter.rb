# Billetto API adapter
module Billetto
  class Adapter
    include HTTParty
    base_uri "https://api.billetto.com"

    def initialize(api_key:)
      @api_key = api_key
    end

    def fetch_events(page: 1, per_page: 20)
      response = self.class.get(
        "/v3/events",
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

    attr_reader :api_key

    def headers
      {
        "Authorization" => "Bearer #{api_key}",
        "Content-Type" => "application/json"
      }
    end

    def handle_response(response)
      case response.code
      when 200..299
        response.parsed_response
      when 401
        raise AuthenticationError, "Invalid API key"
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
