class Event < ApplicationRecord
  has_many :votes, dependent: :destroy

  validates :title, presence: true
  validates :external_id, presence: true, uniqueness: true
  validates :start_date, presence: true

  # Calculated vote counts
  def upvotes_count
    votes.where(vote_type: "upvote").count
  end

  def downvotes_count
    votes.where(vote_type: "downvote").count
  end

  def total_votes
    upvotes_count - downvotes_count
  end

  # For identifying the object type
  def to_param
    "evt_#{id}"
  end
end
