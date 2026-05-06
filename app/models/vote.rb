class Vote < ApplicationRecord
  belongs_to :event

  validates :clerk_user_id, presence: true
  validates :vote_type, presence: true, inclusion: { in: %w[upvote downvote] }
  validates :clerk_user_id, uniqueness: { scope: :event_id, message: "has already voted on this event" }
end
