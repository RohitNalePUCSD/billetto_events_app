require "rails_helper"

RSpec.describe VotesController, type: :controller do
  describe "POST #create" do
    let(:event) { create(:event) }

    context "when user is not authenticated" do
      it "redirects to root path with alert" do
        post :create, params: { event_id: event.id, vote_type: "upvote" }

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Please sign in to vote")
      end

      it "does not create a vote" do
        expect {
          post :create, params: { event_id: event.id, vote_type: "upvote" }
        }.not_to change(Vote, :count)
      end
    end

    context "when user is authenticated" do
      before do
        session[:clerk_user_id] = "user_123"
      end

      it "creates a vote" do
        expect {
          post :create, params: { event_id: event.id, vote_type: "upvote" }
        }.to change(Vote, :count).by(1)
      end

      it "redirects to root path with notice" do
        post :create, params: { event_id: event.id, vote_type: "upvote" }

        expect(response).to redirect_to(root_path)
        expect(flash[:notice]).to eq("Vote recorded successfully!")
      end

      it "handles invalid vote type" do
        post :create, params: { event_id: event.id, vote_type: "invalid" }

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to be_present
      end

      it "handles non-existent event" do
        post :create, params: { event_id: 99999, vote_type: "upvote" }

        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Event not found")
      end

      it "replaces existing vote from same user" do
        create(:vote, event: event, clerk_user_id: "user_123", vote_type: "upvote")

        expect {
          post :create, params: { event_id: event.id, vote_type: "downvote" }
        }.not_to change(Vote, :count)

        expect(event.votes.last.vote_type).to eq("downvote")
      end
    end
  end
end
