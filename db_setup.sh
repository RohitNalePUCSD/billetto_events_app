#!/bin/bash

# Database Setup Script for Billetto Events App
echo "🚀 Setting up Billetto Events App Database..."
echo ""

# Check if PostgreSQL is running
if ! pgrep -x postgres > /dev/null; then
    echo "❌ PostgreSQL is not running!"
    echo "Starting PostgreSQL..."
    brew services start postgresql 2>/dev/null || sudo service postgresql start 2>/dev/null || echo "Please start PostgreSQL manually"
    sleep 2
fi

# Drop existing databases (optional, commented out for safety)
# echo "Dropping existing databases..."
# bin/rails db:drop

# Create databases
echo "📦 Creating databases..."
bin/rails db:create

# Run migrations
echo "🔧 Running migrations..."
bin/rails db:migrate

# Check if we should seed data
read -p "Do you want to create sample events for testing? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🌱 Creating sample data..."
    bin/rails runner "
      3.times do |i|
        Event.create!(
          external_id: \"sample_#{SecureRandom.hex(4)}\",
          title: \"Sample Event #{i + 1}\",
          description: \"This is a sample event for testing. You can vote on this!\",
          start_date: (i + 1).weeks.from_now,
          image_url: \"https://picsum.photos/400/300?random=#{i}\"
        )
      end
      puts \"✅ Created 3 sample events\"
    "
fi

echo ""
echo "✅ Database setup complete!"
echo ""
echo "Next steps:"
echo "1. Configure your API keys: EDITOR='code --wait' bin/rails credentials:edit"
echo "2. Start the server: bin/rails server"
echo "3. Visit: http://localhost:3000"
echo ""
