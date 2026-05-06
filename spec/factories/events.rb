FactoryBot.define do
  factory :event do
    external_id { "billetto_#{SecureRandom.hex(8)}" }
    title { Faker::Lorem.sentence(word_count: 3) }
    description { Faker::Lorem.paragraph }
    start_date { 1.week.from_now }
    image_url { Faker::Internet.url }
  end
end
