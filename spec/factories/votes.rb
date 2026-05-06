FactoryBot.define do
  factory :vote do
    association :event
    clerk_user_id { "user_#{SecureRandom.hex(8)}" }
    vote_type { "upvote" }

    trait :upvote do
      vote_type { "upvote" }
    end

    trait :downvote do
      vote_type { "downvote" }
    end
  end
end
