class EventsController < ApplicationController
  def index
    @events = Event.order(start_date: :asc).includes(:votes)
  end

  def sync
    result = Billetto::SyncEvents.new.call
    redirect_to events_path, notice: "Synced #{result[:synced]} events successfully"
  rescue Billetto::Error => e
    redirect_to events_path, alert: "Sync failed: #{e.message}"
  end
end
