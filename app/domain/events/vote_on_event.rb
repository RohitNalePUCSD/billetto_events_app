# Self-executing command for voting on events
require_relative 'domain_events'

module Events
  class VoteOnEvent
    include Command::Executable

    attribute :event_id, :integer
    attribute :clerk_user_id, :string
    attribute :vote_type, :string

    validates :event_id, :clerk_user_id, :vote_type, presence: true
    validates :vote_type, inclusion: { in: %w[upvote downvote] }

    def call
      raise ActiveModel::ValidationError.new(self) unless valid?

      event = Event.find(event_id)

      ApplicationRecord.transaction do
        # Remove existing vote if any
        event.votes.where(clerk_user_id: clerk_user_id).destroy_all

        # Create new vote
        vote = event.votes.create!(
          clerk_user_id: clerk_user_id,
          vote_type: vote_type
        )

        # Publish domain event
        event_class = vote_type == "upvote" ? EventUpvoted : EventDownvoted

        domain_event = event_class.strict(
          data: {
            event_id: event.id,
            vote_id: vote.id,
            clerk_user_id: clerk_user_id
          }
        )

        # Publish to all relevant streams
        streams = domain_event.stream_names
        event_store.publish(domain_event, stream_name: streams.first)

        # Link to additional streams
        streams[1..-1].each do |stream_name|
          event_store.link([domain_event.event_id], stream_name: stream_name)
        end
      end
    end
  end
end
