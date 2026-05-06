# Billetto Events App

A Ruby on Rails application that fetches events from the Billetto API and implements an event-driven voting system using Rails Event Store and Clerk.com authentication.

## Features

- 📅 **Event Ingestion**: Syncs events from Billetto API
- 👍 **Voting System**: Upvote/downvote events with real-time counts
- 🔐 **Authentication**: Secure user authentication via Clerk.com
- 📊 **Event-Driven Architecture**: Built with Rails Event Store for auditability
- ✅ **Comprehensive Tests**: Model, integration, and browser tests

## Architecture

This application follows an event-driven architecture with:

- **Domain Events**: All state changes are recorded as immutable events
- **Command Pattern**: Business logic encapsulated in commands
- **Anti-Corruption Layer**: Billetto API wrapped in adapter pattern
- **Read Models**: Optimized data views for queries

```
app/
├── domain/               # Business domain logic
│   └── events/          # Events domain module
├── integrations/        # External API integrations (ACL)
│   └── billetto/       # Billetto API adapter
├── models/             # ActiveRecord models
└── controllers/        # Thin controllers (parse params, send commands)
```

## Tech Stack

- **Ruby**: 3.2+
- **Rails**: 7.0+
- **Database**: PostgreSQL
- **Event Store**: Rails Event Store
- **Authentication**: Clerk.com
- **Testing**: RSpec, Capybara, Factory Bot
- **HTTP Client**: HTTParty

## Prerequisites

- Ruby 3.2 or higher
- PostgreSQL 14 or higher
- Node.js 18+ (for assets)
- Billetto API account and API key
- Clerk.com account and API keys

## Setup Instructions

### 1. Clone and Install

```bash
# Clone the repository
git clone <your-repo-url>
cd billetto_events_app

# Install dependencies
bundle install
```

### 2. Database Setup

```bash
# Create database
rails db:create

# Run migrations
rails db:migrate
```

### 3. Configure Credentials

```bash
# Edit credentials
EDITOR="code --wait" rails credentials:edit
```

Add the following:

```yaml
billetto:
  api_key: your_billetto_api_key_here

clerk:
  publishable_key: your_clerk_publishable_key
  secret_key: your_clerk_secret_key
```

### 4. Environment Variables (Optional)

Create `.env` file for local development:

```bash
BILLETTO_API_KEY=your_key_here
CLERK_PUBLISHABLE_KEY=pk_test_xxx
CLERK_SECRET_KEY=sk_test_xxx
```

### 5. Start the Server

```bash
# Start Rails server
rails server

# Visit http://localhost:3000
```

## Usage

### Syncing Events from Billetto

```bash
# Via UI: Click "Sync Events" button on events page

# Via Rails console:
rails console
> Billetto::SyncEvents.new.call

# Via rake task (optional):
rails events:sync
```

### Voting on Events

1. Navigate to http://localhost:3000/events
2. Click "Sign In" (Clerk authentication)
3. Click 👍 or 👎 on any event
4. Vote counts update immediately

### Viewing Event Store

```bash
rails console

# View all events for a specific event
> event = Event.first
> event_store = Rails.configuration.event_store
> event_store.read.stream("Event$#{event.tid}").each { |e| puts e.inspect }

# View all events by a user
> event_store.read.stream("User$user_2abc123").each { |e| puts e.inspect }
```

## Testing

### Run All Tests

```bash
bundle exec rspec
```

### Run Specific Test Suites

```bash
# Model tests
bundle exec rspec spec/models

# Controller tests
bundle exec rspec spec/controllers

# Domain tests
bundle exec rspec spec/domain

# Browser tests (E2E)
bundle exec rspec spec/system
```

### Test Coverage

```bash
# Run with coverage report
COVERAGE=true bundle exec rspec

# View coverage report
open coverage/index.html
```

## API Integration

### Billetto API

- **Endpoint**: https://api.billetto.com/v3/events
- **Authentication**: Bearer token
- **Documentation**: https://api.billetto.com/reference/list-public-events

**Setting up API access:**
1. Create account at billetto.com
2. Generate API key from dashboard
3. Add key to Rails credentials (see step 3 above)

### Clerk.com Authentication

- **Documentation**: https://clerk.com/docs
- **SDK**: clerk-sdk-ruby

**Setting up Clerk:**
1. Create account at clerk.com
2. Create new application
3. Copy publishable and secret keys
4. Add to Rails credentials
5. Configure allowed domains in Clerk dashboard

## Project Structure

```
billetto_events_app/
├── app/
│   ├── domain/
│   │   └── events/
│   │       ├── events.rb              # Module & subscriptions
│   │       ├── domain_events.rb       # Event definitions
│   │       ├── vote_on_event.rb       # Self-executing command
│   │       └── voting_process.rb      # Process manager
│   ├── integrations/
│   │   └── billetto/
│   │       ├── billetto.rb            # Module definition
│   │       ├── adapter.rb             # API client
│   │       └── sync_events.rb         # Sync command
│   ├── models/
│   │   ├── event.rb                   # Event model
│   │   └── vote.rb                    # Vote model
│   ├── controllers/
│   │   ├── events_controller.rb       # Events CRUD
│   │   └── votes_controller.rb        # Voting actions
│   └── views/
│       └── events/
│           └── index.html.erb         # Events listing
├── lib/
│   ├── command.rb                     # Command pattern implementation
│   ├── command/                       # Command bus classes
│   └── application_subscriptions.rb  # Event subscriptions registry
├── spec/                              # Tests
├── config/
│   └── initializers/
│       ├── rails_event_store.rb      # Event store config
│       ├── billetto.rb               # Billetto adapter config
│       └── object_repository.rb      # TypeID registry
└── db/
    ├── migrate/                       # Database migrations
    └── schema.rb                      # Current schema
```

## Key Design Decisions

### 1. Event-Driven Architecture
All state changes are recorded as domain events, providing:
- **Auditability**: Full history of all actions
- **Decoupling**: Modules communicate via events
- **Extensibility**: Add features by subscribing to events

### 2. Command Pattern
All business logic flows through commands:
- Controllers parse params and send commands
- Commands execute business logic
- Command bus handles transactions and instrumentation

### 3. Anti-Corruption Layer (ACL)
Billetto API is wrapped in an adapter:
- Custom error classes prevent external errors from leaking
- API structure changes don't affect domain code
- Easy to mock/stub in tests

### 4. TypeIDs
Using TypeID for primary keys (`evt_123`, `vot_456`):
- Type-safe identifiers
- URL-friendly
- Non-sequential (security)

### 5. Vote Calculation Strategy
Vote counts calculated on-the-fly:
- **Current**: Simple, always accurate
- **Future**: Read model for high scale

## Assumptions

1. **One Vote Per User**: Each user can vote once per event
2. **Billetto as Source of Truth**: Events are immutable after sync
3. **Clerk Manages Users**: No local user table needed
4. **Vote Changes Replace**: Upvote then downvote = downvote only

## Future Enhancements

### High Priority
- [ ] Background job for event syncing
- [ ] Read model for vote counts (performance)
- [ ] Webhook receiver for Billetto events
- [ ] Email notifications for highly-voted events

### Medium Priority
- [ ] Event categories/filtering
- [ ] User voting history page
- [ ] Export events to CSV
- [ ] Admin dashboard

### Low Priority
- [ ] GraphQL API
- [ ] Mobile app
- [ ] Social sharing
- [ ] Event recommendations

## Troubleshooting

### Common Issues

**Issue**: `PG::ConnectionBad`  
**Solution**: Ensure PostgreSQL is running: `brew services start postgresql`

**Issue**: `Billetto::AuthenticationError`  
**Solution**: Check API key in credentials: `rails credentials:edit`

**Issue**: Clerk authentication not working  
**Solution**: 
1. Check Clerk keys in credentials
2. Verify allowed domains in Clerk dashboard
3. Check session cookie settings

**Issue**: Tests failing  
**Solution**: 
```bash
RAILS_ENV=test rails db:drop db:create db:migrate
bundle exec rspec
```

### Debug Mode

```bash
# Enable verbose logging
RAILS_LOG_LEVEL=debug rails s

# Check event store
rails console
> Rails.configuration.event_store.read.count
```

## Performance Considerations

### Current Scale
- Handles: ~1,000 events, ~10,000 votes
- Vote count calculation: O(n) where n = votes per event

### Scaling Strategy
1. **Cache vote counts** in read model
2. **Background jobs** for event sync
3. **Database indexes** on foreign keys and lookup fields
4. **Redis cache** for frequently accessed data

## Security

- ✅ Authentication required for voting
- ✅ CSRF protection enabled
- ✅ SQL injection prevented (parameterized queries)
- ✅ XSS protection (Rails escaping)
- ✅ API keys stored in encrypted credentials
- ✅ Database constraints prevent duplicate votes

## Testing Philosophy

- **Model tests**: Data integrity, business logic
- **Controller tests**: Authorization, params parsing
- **Domain tests**: Event publishing, command execution
- **System tests**: E2E user flows

Aim for:
- 90%+ test coverage
- All business-critical paths tested
- Fast test suite (< 1 minute)

## Quick Reference

### Sync Events
```ruby
Billetto::SyncEvents.new.call
```

### Cast Vote
```ruby
Events::VoteOnEvent.new(
  tid: 'evt_123',
  clerk_user_id: 'user_abc',
  vote_type: 'upvote'
).call
```

### Query Event Store
```ruby
event_store.read.stream("Event$evt_123").to_a
```

### Run Tests
```bash
bundle exec rspec
```

### Start Server
```bash
rails s
```

---

## Documentation

- [Implementation Guide](IMPLEMENTATION_GUIDE.md) - Detailed step-by-step implementation
- [Interview Preparation](INTERVIEW_PREP.md) - Design decisions and interview talking points
- [Developer's Guide](Developer's%20Guide%20-%20billetto.pdf) - Company architecture patterns
# billetto_events_app
