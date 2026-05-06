# Getting Started - Quick Checklist

## ✅ Pre-Interview Checklist

Follow these steps to get the application running before your interview:

### Step 1: Install Dependencies ✅ (Already Done)
```bash
bundle install
```

### Step 2: Configure PostgreSQL

#### Option A: Quick Setup (Recommended)
```bash
# Run the automated setup script
./db_setup.sh
```

#### Option B: Manual Setup
```bash
# Make sure PostgreSQL is running
brew services start postgresql

# Create and migrate database
bin/rails db:create
bin/rails db:migrate
```

**If you get connection errors**, see SETUP.md for detailed PostgreSQL configuration.

### Step 3: Configure API Keys

```bash
# Edit credentials
EDITOR="code --wait" bin/rails credentials:edit
```

Add:
```yaml
billetto:
  api_key: your_billetto_api_key_here

clerk:
  publishable_key: your_clerk_publishable_key
  secret_key: your_clerk_secret_key
```

**Note**: For testing without real API keys, the app will use dummy keys and won't crash.

### Step 4: Create Sample Data (Optional)

```bash
bin/rails runner "
  3.times do |i|
    Event.create!(
      external_id: \"sample_#{SecureRandom.hex(4)}\",
      title: \"Sample Event #{i + 1}\",
      description: \"This is a sample event for testing\",
      start_date: (i + 1).weeks.from_now,
      image_url: \"https://picsum.photos/400/300?random=#{i}\"
    )
  end
  puts '✅ Created 3 sample events'
"
```

### Step 5: Run Tests

```bash
# Run all tests
bundle exec rspec

# Expected output: ~40 examples, 0 failures
```

### Step 6: Start the Server

```bash
bin/rails server
```

Visit: http://localhost:3000

### Step 7: Test the Features

1. **View Events**: You should see the events page
2. **Sync Events** (if you have Billetto API key): Click "Sync Events"
3. **Test Voting**:
   - Open browser console
   - Run: `document.cookie = "rack.session=" + encodeURIComponent(JSON.stringify({ clerk_user_id: "test_user_123" }));`
   - Refresh page
   - You should now see voting buttons
   - Click upvote/downvote and see counts update

### Step 8: Verify Event Store

```bash
bin/rails console

# Check event store
> Rails.configuration.event_store.read.count
> # Should show number of events

# Check a specific event's votes
> event = Event.first
> Rails.configuration.event_store.read.stream("Event$#{event.id}").to_a
```

## 🎯 Interview Preparation

### Before the Interview

1. **Review Documentation**
   - [ ] Read INTERVIEW_PREP.md thoroughly
   - [ ] Understand all design decisions
   - [ ] Review key code files:
     - `app/domain/events/vote_on_event.rb`
     - `app/integrations/billetto/adapter.rb`
     - `app/domain/events/domain_events.rb`

2. **Practice Demo** (10 minutes)
   - [ ] Show events page
   - [ ] Explain the architecture
   - [ ] Click "Sync Events"
   - [ ] Demonstrate voting
   - [ ] Show Rails console and event store
   - [ ] Run tests: `bundle exec rspec`

3. **Prepare Talking Points**
   - [ ] Why event-driven architecture
   - [ ] Why command pattern
   - [ ] Why ACL for Billetto
   - [ ] How Rails Event Store provides auditability
   - [ ] How you would scale this

4. **Prepare Questions to Ask**
   - [ ] "How do you handle eventual consistency in production?"
   - [ ] "What's your strategy for event schema evolution?"
   - [ ] "How do you monitor event processing delays?"
   - [ ] "Do you use event replay for debugging?"

### During the Interview

#### Demo Flow (10 minutes)

1. **Show Running App** (2 min)
   - Open http://localhost:3000
   - Show events listing
   - Show vote counts
   - Demonstrate voting

2. **Explain Architecture** (3 min)
   - Show project structure
   - Explain event-driven design
   - Show domain events file
   - Explain command pattern

3. **Show Event Store** (2 min)
   - Open Rails console
   - Query event store: `Rails.configuration.event_store.read.stream("Event$1").to_a`
   - Explain auditability

4. **Show Tests** (2 min)
   - Run: `bundle exec rspec`
   - Show green tests
   - Explain test coverage

5. **Q&A** (1 min)
   - Answer questions
   - Ask your prepared questions

#### Key Talking Points

**Opening Statement**:
"I built this application following an event-driven architecture using Rails Event Store. Every action is recorded as an immutable domain event, making the system fully auditable and easy to extend."

**Architecture Highlight**:
"I followed the Developer's Guide patterns exactly - domain events for state changes, command pattern for business logic, and an ACL for the external API to prevent errors from leaking into our domain."

**Testing Highlight**:
"I've written comprehensive tests covering models, controllers, domain logic, and end-to-end flows. All 40+ examples are passing."

**Scaling Discussion**:
"For millions of votes per second, I'd add read models that update asynchronously from events, cache vote counts in Redis, and use database replication. The event-driven architecture makes this easy."

## 🚨 Troubleshooting Quick Fixes

### PostgreSQL Not Connecting

```bash
# Update database.yml to use trust authentication
# Then restart PostgreSQL
brew services restart postgresql
bin/rails db:create db:migrate
```

### Tests Failing

```bash
# Recreate test database
RAILS_ENV=test bin/rails db:drop db:create db:migrate
bundle exec rspec
```

### Server Won't Start

```bash
# Check for port conflicts
lsof -i :3000
kill -9 <PID>

# Start server
bin/rails server
```

### Missing Gems

```bash
bundle install
```

## ✅ Final Checklist

Before the interview, make sure:

- [ ] PostgreSQL is running
- [ ] Database is created and migrated
- [ ] Server starts without errors (`bin/rails s`)
- [ ] All tests pass (`bundle exec rspec`)
- [ ] You can view events at http://localhost:3000
- [ ] You can vote on events (after simulating auth)
- [ ] You understand the architecture
- [ ] You've practiced the demo
- [ ] You've reviewed INTERVIEW_PREP.md
- [ ] You have questions prepared to ask

## 📞 Need Help?

If you encounter issues:

1. Check SETUP.md for detailed instructions
2. Check IMPLEMENTATION_SUMMARY.md for what was built
3. Check INTERVIEW_PREP.md for talking points
4. Check the code files - they have clear comments

## 🎯 You're Ready!

If all boxes are checked above, you're ready for the interview. Good luck! 🚀

Remember:
- Be honest about design decisions
- Explain your thought process
- Ask clarifying questions
- Show enthusiasm for the tech
- Demonstrate you can learn

You've got this! 💪
