# Rails Event Store configuration
require "rails_event_store"

Rails.configuration.to_prepare do
  Rails.configuration.event_store = RailsEventStore::Client.new

  # Subscribe to events
  # ApplicationSubscriptions.call(Rails.configuration.event_store)
end
