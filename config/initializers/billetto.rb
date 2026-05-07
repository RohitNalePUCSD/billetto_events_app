# Billetto API configuration
# Now using ENV variables instead of Rails credentials for better security
Rails.configuration.to_prepare do
  Rails.configuration.billetto = Billetto::Adapter.new(
    access_key_id: ENV.fetch("BILLETTO_ACCESS_KEY_ID"),
    access_key_secret: ENV.fetch("BILLETTO_ACCESS_KEY_SECRET")
  )
end
