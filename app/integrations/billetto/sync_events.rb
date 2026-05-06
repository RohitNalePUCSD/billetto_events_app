# Command to sync events from Billetto API
module Billetto
  class SyncEvents
    include Command::Executable

    def call
      billetto = Rails.configuration.billetto

      response = billetto.fetch_events
      events_data = response["events"] || []

      events_data.each do |event_data|
        ingest_event(event_data)
      end

      { synced: events_data.size }
    rescue Billetto::Error => e
      Rails.logger.error("Billetto sync failed: #{e.message}")
      raise
    end

    private

    def ingest_event(data)
      event = Event.find_or_initialize_by(external_id: data["id"].to_s)

      ApplicationRecord.transaction do
        is_new = event.new_record?

        event.assign_attributes(
          title: data["title"],
          description: data["description"],
          start_date: parse_date(data["start_date"]),
          image_url: data["image_url"]
        )

        event.save!

        if is_new
          publish_ingestion_event(event)
        end
      end
    end

    def parse_date(date_string)
      return Time.current unless date_string
      Time.parse(date_string)
    rescue ArgumentError
      Time.current
    end

    def publish_ingestion_event(event)
      event_store.publish(
        Events::EventIngested.strict(
          data: {
            event_id: event.id,
            external_id: event.external_id,
            title: event.title,
            description: event.description.to_s,
            start_date: event.start_date.iso8601,
            image_url: event.image_url.to_s
          }
        )
      )
    end
  end
end
