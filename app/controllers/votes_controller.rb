class VotesController < ApplicationController
  before_action :require_authentication

  def create
    Events::VoteOnEvent.new(
      event_id: params[:event_id],
      clerk_user_id: current_user_id,
      vote_type: params[:vote_type]
    ).call

    redirect_to root_path, notice: "Vote recorded successfully!"
  rescue ActiveRecord::RecordInvalid, ActiveModel::ValidationError => e
    redirect_to root_path, alert: e.message
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Event not found"
  end

  private

  def require_authentication
    unless authenticated?
      redirect_to root_path, alert: "Please sign in to vote"
    end
  end

  def authenticated?
    # Check if user is authenticated via Clerk
    session[:clerk_user_id].present?
  end

  def current_user_id
    session[:clerk_user_id]
  end
end
