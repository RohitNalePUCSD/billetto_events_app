# Rails Event Store configuration
require "rails_event_store"
require "aggregate_root"
require "arkency/command_bus"

Rails.configuration.to_prepare do
  Rails.configuration.event_store = RailsEventStore::Client.new

  # Subscribe to events
  # ApplicationSubscriptions.call(Rails.configuration.event_store)

  # Configure command bus
  Rails.application.command_bus = Arkency::CommandBus.new

  # Register commands (self-executing commands auto-register)
  # Rails.application.command_bus.register(...)
end
