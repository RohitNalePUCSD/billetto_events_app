require "rails_helper"

RSpec.describe Event, type: :model do
  describe "associations" do
    it { should have_many(:votes).dependent(:destroy) }
  end

  describe "validations" do
    subject { build(:event) }

    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:external_id) }
    it { should validate_presence_of(:start_date) }
    it { should validate_uniqueness_of(:external_id) }
  end

  describe "#upvotes_count" do
    let(:event) { create(:event) }

    it "returns the count of upvotes" do
      create(:vote, :upvote, event: event)
      create(:vote, :upvote, event: event)
      create(:vote, :downvote, event: event)

      expect(event.upvotes_count).to eq(2)
    end
  end

  describe "#downvotes_count" do
    let(:event) { create(:event) }

    it "returns the count of downvotes" do
      create(:vote, :upvote, event: event)
      create(:vote, :downvote, event: event)
      create(:vote, :downvote, event: event)

      expect(event.downvotes_count).to eq(2)
    end
  end

  describe "#total_votes" do
    let(:event) { create(:event) }

    it "calculates net votes (upvotes - downvotes)" do
      3.times { create(:vote, :upvote, event: event) }
      1.times { create(:vote, :downvote, event: event) }

      expect(event.total_votes).to eq(2)
    end

    it "returns negative value when more downvotes" do
      1.times { create(:vote, :upvote, event: event) }
      3.times { create(:vote, :downvote, event: event) }

      expect(event.total_votes).to eq(-2)
    end
  end
end
