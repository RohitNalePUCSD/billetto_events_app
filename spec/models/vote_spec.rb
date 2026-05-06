require "rails_helper"

RSpec.describe Vote, type: :model do
  describe "associations" do
    it { should belong_to(:event) }
  end

  describe "validations" do
    subject { build(:vote) }

    it { should validate_presence_of(:clerk_user_id) }
    it { should validate_presence_of(:vote_type) }
    it { should validate_inclusion_of(:vote_type).in_array(%w[upvote downvote]) }

    it "validates uniqueness of clerk_user_id scoped to event_id" do
      event = create(:event)
      create(:vote, event: event, clerk_user_id: "user_123")

      duplicate_vote = build(:vote, event: event, clerk_user_id: "user_123")

      expect(duplicate_vote).not_to be_valid
      expect(duplicate_vote.errors[:clerk_user_id]).to include("has already voted on this event")
    end

    it "allows same user to vote on different events" do
      event1 = create(:event)
      event2 = create(:event)

      create(:vote, event: event1, clerk_user_id: "user_123")
      vote2 = build(:vote, event: event2, clerk_user_id: "user_123")

      expect(vote2).to be_valid
    end
  end
end
