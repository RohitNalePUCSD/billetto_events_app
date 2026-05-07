# Seed file for Billetto Events Application
# Run with: bin/rails db:seed

puts "🌱 Starting seed process..."
puts "=" * 60

# Clear existing data
puts "\n🗑️  Clearing existing data..."
Vote.destroy_all
Event.destroy_all

puts "   ✅ Database cleared"

# Event categories and themes
categories = {
  music: {
    titles: [
      "Summer Music Festival 2026",
      "Jazz Night Under the Stars",
      "Electronic Music Showcase",
      "Classical Symphony Evening",
      "Rock Concert at the Arena",
      "Indie Music Discovery Night",
      "Hip Hop Block Party",
      "Country Music Barn Dance",
      "Blues & Soul Night",
      "Opera Gala Performance"
    ],
    descriptions: [
      "Experience unforgettable live music performances",
      "An evening of soulful melodies and rhythms",
      "Dance the night away with the best DJs",
      "Immerse yourself in timeless musical masterpieces",
      "High-energy performances you won't forget"
    ]
  },
  tech: {
    titles: [
      "Tech Innovation Summit 2026",
      "AI & Machine Learning Conference",
      "Startup Pitch Competition",
      "Web Development Bootcamp",
      "Blockchain & Crypto Expo",
      "DevOps Masterclass Workshop",
      "Mobile App Development Summit",
      "Cybersecurity Workshop",
      "Cloud Computing Conference",
      "IoT Innovation Forum"
    ],
    descriptions: [
      "Discover the latest in technology and innovation",
      "Learn from industry experts and thought leaders",
      "Network with tech professionals and entrepreneurs",
      "Hands-on workshops and practical sessions",
      "Shape the future of technology together"
    ]
  },
  food: {
    titles: [
      "International Food Festival",
      "Wine Tasting Experience",
      "Street Food Carnival",
      "Vegan Food Fair",
      "BBQ Championship 2026",
      "Dessert & Coffee Festival",
      "Farm-to-Table Dinner",
      "Craft Beer Festival",
      "Sushi Making Workshop",
      "Chocolate Lovers Meetup"
    ],
    descriptions: [
      "Savor delicious flavors from around the world",
      "Taste and discover new culinary experiences",
      "A celebration of food, culture, and community",
      "Meet fellow food enthusiasts and chefs",
      "Indulge in gourmet delights and treats"
    ]
  },
  sports: {
    titles: [
      "Marathon 2026 - City Run",
      "Yoga & Wellness Retreat",
      "Football Championship Finals",
      "Tennis Open Tournament",
      "Cycling Challenge 2026",
      "Swimming Competition",
      "Basketball 3v3 Tournament",
      "Rock Climbing Workshop",
      "Triathlon Challenge",
      "Boxing Championship Night"
    ],
    descriptions: [
      "Push your limits and achieve your fitness goals",
      "Join athletes and sports enthusiasts",
      "Experience the thrill of competition",
      "Fun, fitness, and community spirit",
      "Train, compete, and celebrate together"
    ]
  },
  arts: {
    titles: [
      "Contemporary Art Exhibition",
      "Theater Performance - Hamlet",
      "Photography Workshop",
      "Modern Dance Showcase",
      "Film Festival 2026",
      "Stand-up Comedy Night",
      "Poetry Slam Championship",
      "Painting Workshop for Beginners",
      "Street Art & Graffiti Tour",
      "Sculpture Exhibition"
    ],
    descriptions: [
      "Explore creativity and artistic expression",
      "Be inspired by talented artists and performers",
      "Immerse yourself in culture and creativity",
      "Celebrate the power of art and imagination",
      "A unique cultural experience awaits"
    ]
  },
  business: {
    titles: [
      "Entrepreneurship Conference",
      "Marketing Strategy Summit",
      "Leadership Workshop 2026",
      "Real Estate Investment Forum",
      "Financial Planning Seminar",
      "E-commerce Growth Conference",
      "Sales Mastery Bootcamp",
      "Networking Mixer Event",
      "Women in Business Summit",
      "Franchise Opportunities Expo"
    ],
    descriptions: [
      "Grow your business and professional network",
      "Learn strategies from successful entrepreneurs",
      "Connect with investors and partners",
      "Master the skills to succeed in business",
      "Transform your career and business"
    ]
  }
}

# Generate 60 events across different categories
puts "\n📅 Creating events..."

events = []
event_counter = 0

categories.each do |category, data|
  data[:titles].each_with_index do |title, idx|
    event_counter += 1

    # Randomize dates (mix of past, present, and future)
    days_offset = rand(-30..90)
    start_date = DateTime.now + days_offset.days + rand(0..23).hours + rand(0..59).minutes

    # Create event
    event = Event.create!(
      external_id: "billetto_#{category}_#{idx + 1}_#{SecureRandom.hex(4)}",
      title: title,
      description: data[:descriptions].sample,
      start_date: start_date,
      image_url: "https://picsum.photos/seed/#{category}#{idx}/400/300"
    )

    events << event

    # Print progress
    print "\r   Progress: #{event_counter}/60 events created"
  end
end

puts "\n   ✅ #{events.count} events created successfully!"

# Create test users with varied voting patterns
puts "\n👥 Creating test votes..."

test_users = [
  { id: "user_music_lover_001", name: "Emma Johnson" },
  { id: "user_tech_geek_002", name: "Michael Chen" },
  { id: "user_foodie_003", name: "Sarah Martinez" },
  { id: "user_athlete_004", name: "David Thompson" },
  { id: "user_artist_005", name: "Olivia Anderson" },
  { id: "user_business_pro_006", name: "James Wilson" },
  { id: "user_explorer_007", name: "Sophia Davis" },
  { id: "user_enthusiast_008", name: "Daniel Brown" },
  { id: "user_curator_009", name: "Isabella Garcia" },
  { id: "user_aficionado_010", name: "Alexander Lee" },
  { id: "user_3DMDMW8HsQR6dSrAiMQEf9NYwWL", name: "Rohit Nale" } # Your real Clerk account
]

vote_counter = 0

# Create realistic voting patterns
events.each_with_index do |event, idx|
  # Determine how popular this event should be (random popularity)
  popularity = rand(0..100)

  num_votes = case popularity
  when 0..20 then rand(0..3)      # Unpopular: 0-3 votes
  when 21..50 then rand(3..8)     # Moderate: 3-8 votes
  when 51..80 then rand(8..15)    # Popular: 8-15 votes
  else rand(15..25)               # Very popular: 15-25 votes
  end

  # Randomly select users to vote
  voters = test_users.sample(num_votes)

  voters.each do |user|
    # 70% upvote, 30% downvote (realistic distribution)
    vote_type = rand(1..10) <= 7 ? "upvote" : "downvote"

    begin
      Vote.create!(
        event: event,
        clerk_user_id: user[:id],
        vote_type: vote_type
      )
      vote_counter += 1
    rescue ActiveRecord::RecordInvalid
      # Skip if user already voted on this event
    end
  end

  # Print progress
  print "\r   Progress: Voting on event #{idx + 1}/60"
end

puts "\n   ✅ #{vote_counter} votes created successfully!"

# Display summary statistics
puts "\n" + "=" * 60
puts "📊 SEED SUMMARY"
puts "=" * 60

puts "\nTotal Events: #{Event.count}"
puts "Total Votes: #{Vote.count}"
puts "\nBreakdown by Category:"

categories.keys.each do |category|
  count = Event.where("title LIKE ?", "%#{category.to_s.capitalize}%").count
  count += Event.where("title LIKE ?", "%#{category}%").count
  puts "  #{category.to_s.capitalize.ljust(15)}: #{count} events"
end

puts "\nVote Distribution:"
puts "  Total Upvotes  : #{Vote.where(vote_type: 'upvote').count}"
puts "  Total Downvotes: #{Vote.where(vote_type: 'downvote').count}"

puts "\nTop 5 Most Popular Events:"
top_events = Event.all.sort_by { |e| -e.total_votes }.first(5)
top_events.each_with_index do |event, idx|
  puts "  #{idx + 1}. #{event.title.truncate(40)} (#{event.upvotes_count}↑ #{event.downvotes_count}↓ = #{event.total_votes})"
end

puts "\nBottom 5 Least Popular Events:"
bottom_events = Event.all.sort_by { |e| e.total_votes }.first(5)
bottom_events.each_with_index do |event, idx|
  puts "  #{idx + 1}. #{event.title.truncate(40)} (#{event.upvotes_count}↑ #{event.downvotes_count}↓ = #{event.total_votes})"
end

puts "\n" + "=" * 60
puts "✅ Seed completed successfully!"
puts "=" * 60
puts "\n💡 Next steps:"
puts "   1. Start server: bin/rails server"
puts "   2. Visit: http://localhost:3000"
puts "   3. Sign in with: rohitnale738@gmail.com"
puts "   4. Browse #{Event.count} events and vote!"
puts "\n"
