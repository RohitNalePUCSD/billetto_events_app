# Self-executing command for voting on events
module Events
  class VoteOnEvent
    include Command::Executable

    attribute :event_id, :integer
    attribute :clerk_user_id, :string
    attribute :vote_type, :string

    validates :event_id, :clerk_user_id, :vote_type, presence: true
    validates :vote_type, inclusion: { in: %w[upvote downvote] }

    def call
      raise ActiveModel::ValidationError, errors unless valid?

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

        event_store.publish(
          event_class.strict(
            data: {
              event_id: event.id,
              vote_id: vote.id,
              clerk_user_id: clerk_user_id
            }
          )
        )
      end
    end
  end
end
