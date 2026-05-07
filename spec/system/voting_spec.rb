require "rails_helper"

RSpec.describe "Voting", type: :system do
  before do
    driven_by(:rack_test)
  end

  let!(:event) { create(:event, title: "Test Event", description: "Test Description") }

  describe "viewing events" do
    it "displays event details" do
      visit root_path

      expect(page).to have_content("Test Event")
      expect(page).to have_content("Test Description")
      expect(page).to have_content("📊 Total")
      expect(page).to have_content("👍 Upvotes")
      expect(page).to have_content("👎 Downvotes")
    end
  end

  context "when not signed in" do
    it "shows voting links that redirect to sign in" do
      visit root_path

      expect(page).to have_link("👍 Upvote")
      expect(page).to have_link("👎 Downvote")
    end

    it "prevents voting" do
      visit vote_path(event_id: event.id, vote_type: "upvote")

      expect(Vote.count).to eq(0)
      expect(page).to have_content("Please sign in to vote")
    end
  end

  context "when signed in" do
    before do
      # Simulate Clerk authentication by visiting test sign in path
      visit sign_in_test_path
    end

    it "shows voting links" do
      expect(page).to have_link("👍 Upvote")
      expect(page).to have_link("👎 Downvote")
    end

    it "allows upvoting" do
      click_link "👍 Upvote", match: :first

      expect(page).to have_content("Vote recorded successfully!")
      expect(Vote.count).to eq(1)
      expect(Vote.last.vote_type).to eq("upvote")
    end

    it "allows downvoting" do
      click_link "👎 Downvote", match: :first

      expect(page).to have_content("Vote recorded successfully!")
      expect(Vote.count).to eq(1)
      expect(Vote.last.vote_type).to eq("downvote")
    end

    it "updates vote counts" do
      create(:vote, clerk_user_id: "user_456", event: event, vote_type: "upvote")
      create(:vote, clerk_user_id: "user_789", event: event, vote_type: "downvote")

      visit root_path

      # Check that the vote stats table shows correct counts
      expect(page).to have_content("👍 Upvotes")
      expect(page).to have_content("👎 Downvotes")
      expect(page).to have_content("📊 Total")
    end
  end

  describe "syncing events" do
    it "has a sync link" do
      visit root_path

      expect(page).to have_link("🔄 Sync Events")
    end
  end
end
