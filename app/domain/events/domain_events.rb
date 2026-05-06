# Domain events for the Events module
module Events
  # Event ingested from Billetto API
  class EventIngested < Fact
    SCHEMA = {
      event_id: Integer,
      external_id: String,
      title: String,
      description: String,
      start_date: String,
      image_url: String
    }.freeze

    def stream_names
      ["Event$#{data.fetch(:event_id)}"]
    end
  end

  # Voting events
  class EventUpvoted < Fact
    SCHEMA = {
      event_id: Integer,
      vote_id: Integer,
      clerk_user_id: String
    }.freeze

    def stream_names
      [
        "Event$#{data.fetch(:event_id)}",
        "User$#{data.fetch(:clerk_user_id)}"
      ]
    end
  end

  class EventDownvoted < Fact
    SCHEMA = {
      event_id: Integer,
      vote_id: Integer,
      clerk_user_id: String
    }.freeze

    def stream_names
      [
        "Event$#{data.fetch(:event_id)}",
        "User$#{data.fetch(:clerk_user_id)}"
      ]
    end
  end
end
