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
      expect(page).to have_content("Total Votes: 0")
    end
  end

  context "when not signed in" do
    it "shows sign in message" do
      visit root_path

      expect(page).to have_content("Sign in to vote")
      expect(page).not_to have_button("Upvote")
    end

    it "prevents voting" do
      visit root_path
      # Attempt to vote directly (bypassing UI)
      page.driver.post votes_path, { event_id: event.id, vote_type: "upvote" }

      expect(Vote.count).to eq(0)
    end
  end

  context "when signed in" do
    before do
      # Simulate Clerk authentication
      page.driver.browser.set_cookie("rack.session=#{CGI.escape({ clerk_user_id: "user_123" }.to_json)}")
      visit root_path
    end

    it "shows voting buttons" do
      expect(page).to have_button("Upvote")
      expect(page).to have_button("Downvote")
    end

    it "allows upvoting" do
      within first(".bg-white.rounded-lg") do
        click_button "Upvote"
      end

      expect(page).to have_content("Vote recorded successfully!")
      expect(Vote.count).to eq(1)
      expect(Vote.last.vote_type).to eq("upvote")
    end

    it "allows downvoting" do
      within first(".bg-white.rounded-lg") do
        click_button "Downvote"
      end

      expect(page).to have_content("Vote recorded successfully!")
      expect(Vote.count).to eq(1)
      expect(Vote.last.vote_type).to eq("downvote")
    end

    it "updates vote counts" do
      create(:vote, :upvote, event: event)
      create(:vote, :downvote, event: event)

      visit root_path

      expect(page).to have_content("Total Votes: 0")
      expect(page).to have_content("👍 1")
      expect(page).to have_content("👎 1")
    end
  end

  describe "syncing events" do
    it "has a sync button" do
      visit root_path

      expect(page).to have_button("Sync Events")
    end
  end
end
