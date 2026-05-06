# Billetto API configuration
Rails.configuration.to_prepare do
  api_key = Rails.application.credentials.dig(:billetto, :api_key) || ENV["BILLETTO_API_KEY"]

  Rails.configuration.billetto = Billetto::Adapter.new(
    api_key: api_key || "dummy_key_for_development"
  )
end
