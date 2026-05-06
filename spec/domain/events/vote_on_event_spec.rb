require "rails_helper"

RSpec.describe Events::VoteOnEvent do
  let(:event) { create(:event) }
  let(:event_store) { Rails.configuration.event_store }

  describe "#call" do
    let(:command) do
      described_class.new(
        event_id: event.id,
        clerk_user_id: "user_123",
        vote_type: "upvote"
      )
    end

    it "creates a vote record" do
      expect {
        command.call
      }.to change(Vote, :count).by(1)
    end

    it "publishes EventUpvoted event" do
      command.call

      events = event_store.read.stream("Event$#{event.id}").to_a
      expect(events).not_to be_empty

      last_event = events.last
      expect(last_event).to be_a(Events::EventUpvoted)
      expect(last_event.data[:event_id]).to eq(event.id)
      expect(last_event.data[:clerk_user_id]).to eq("user_123")
    end

    it "publishes event to user stream" do
      command.call

      events = event_store.read.stream("User$user_123").to_a
      expect(events).not_to be_empty

      last_event = events.last
      expect(last_event).to be_a(Events::EventUpvoted)
    end

    context "when vote_type is downvote" do
      let(:command) do
        described_class.new(
          event_id: event.id,
          clerk_user_id: "user_123",
          vote_type: "downvote"
        )
      end

      it "publishes EventDownvoted event" do
        command.call

        events = event_store.read.stream("Event$#{event.id}").to_a
        last_event = events.last

        expect(last_event).to be_a(Events::EventDownvoted)
      end
    end

    context "when user changes vote" do
      before do
        create(:vote, event: event, clerk_user_id: "user_123", vote_type: "upvote")
      end

      it "replaces existing vote" do
        downvote_command = described_class.new(
          event_id: event.id,
          clerk_user_id: "user_123",
          vote_type: "downvote"
        )

        expect {
          downvote_command.call
        }.not_to change(Vote, :count)

        expect(event.votes.where(clerk_user_id: "user_123").first.vote_type).to eq("downvote")
      end
    end

    context "with invalid parameters" do
      it "raises error for missing event_id" do
        invalid_command = described_class.new(
          clerk_user_id: "user_123",
          vote_type: "upvote"
        )

        expect {
          invalid_command.call
        }.to raise_error(ActiveModel::ValidationError)
      end

      it "raises error for invalid vote_type" do
        invalid_command = described_class.new(
          event_id: event.id,
          clerk_user_id: "user_123",
          vote_type: "invalid"
        )

        expect {
          invalid_command.call
        }.to raise_error(ActiveModel::ValidationError)
      end
    end
  end
end
