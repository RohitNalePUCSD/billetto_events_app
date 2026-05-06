# Setup Guide

## Prerequisites

Make sure you have the following installed:
- Ruby 3.2+ (`ruby --version`)
- PostgreSQL 14+ (`postgres --version`)
- Bundler (`gem install bundler`)

## Step 1: Install Dependencies

```bash
bundle install
```

## Step 2: Configure Database

### Option A: PostgreSQL without password (recommended for local development)

Edit your PostgreSQL configuration to allow local connections without password:

1. Find your `pg_hba.conf` file:
   ```bash
   # On macOS with Homebrew:
   /opt/homebrew/var/postgres/pg_hba.conf
   # or
   /usr/local/var/postgres/pg_hba.conf
   ```

2. Add or modify this line for local connections:
   ```
   # TYPE  DATABASE        USER            ADDRESS                 METHOD
   local   all             all                                     trust
   host    all             all             127.0.0.1/32           trust
   host    all             all             ::1/128                trust
   ```

3. Restart PostgreSQL:
   ```bash
   brew services restart postgresql
   ```

### Option B: Use PostgreSQL with username/password

Update `config/database.yml` to include your PostgreSQL credentials:

```yaml
development:
  <<: *default
  database: billetto_events_app_development
  host: localhost
  username: your_postgres_username
  password: your_postgres_password
```

## Step 3: Create and Migrate Database

```bash
bin/rails db:create
bin/rails db:migrate
```

If you encounter connection errors, verify PostgreSQL is running:
```bash
brew services list | grep postgresql
# Should show "started"
```

## Step 4: Configure API Keys

### Billetto API

1. Go to https://billetto.com and create an account
2. Generate an API key from your dashboard
3. Add the key to Rails credentials:

```bash
EDITOR="code --wait" bin/rails credentials:edit
```

Add:
```yaml
billetto:
  api_key: your_billetto_api_key_here
```

### Clerk.com Authentication

1. Create account at https://clerk.com
2. Create a new application
3. Get your publishable and secret keys
4. Add to Rails credentials:

```bash
EDITOR="code --wait" bin/rails credentials:edit
```

Add:
```yaml
clerk:
  publishable_key: pk_test_xxxxxxxxxxxxx
  secret_key: sk_test_xxxxxxxxxxxxx
```

## Step 5: Start the Application

```bash
bin/rails server
```

Visit http://localhost:3000

## Step 6: Sync Events from Billetto

1. Go to http://localhost:3000
2. Click "Sync Events" button
3. Events will be fetched and displayed

## Step 7: Test Authentication and Voting

For development/testing, you can simulate authentication by setting the session:

Open Rails console:
```bash
bin/rails console
```

Then in your browser console:
```javascript
document.cookie = "rack.session=" + encodeURIComponent(JSON.stringify({ clerk_user_id: "test_user_123" }));
```

Refresh the page and you should see voting buttons.

## Running Tests

```bash
# Run all tests
bundle exec rspec

# Run specific test files
bundle exec rspec spec/models
bundle exec rspec spec/controllers
bundle exec rspec spec/domain
bundle exec rspec spec/system
```

## Troubleshooting

### PostgreSQL Connection Issues

**Error**: `fe_sendauth: no password supplied`

**Solution**: Follow Option A above to configure PostgreSQL for local trust authentication.

**Error**: `database "billetto_events_app_development" does not exist`

**Solution**:
```bash
bin/rails db:create
```

### Gem Installation Issues

**Error**: `Could not find gem 'xxx'`

**Solution**:
```bash
bundle install
```

### Rails Event Store Issues

**Error**: `uninitialized constant RailsEventStore`

**Solution**: The event store is configured in `config/initializers/rails_event_store.rb`. Make sure you've run:
```bash
bin/rails db:migrate
```

### Clerk Authentication Not Working

For development, Clerk integration requires:
1. Valid API keys in credentials
2. Clerk SDK properly configured
3. For testing, you can bypass Clerk by manually setting the session

## Next Steps

1. **Test the voting feature**: Sign in and vote on events
2. **Explore the event store**: Open Rails console and query events
   ```ruby
   Rails.configuration.event_store.read.count
   Rails.configuration.event_store.read.stream("Event$1").to_a
   ```
3. **Run the full test suite**: `bundle exec rspec`
4. **Review the code**: Check implementation guide for architecture details

## Development Notes

- **Event Store**: All votes are recorded as domain events
- **Command Pattern**: Business logic is in commands, not controllers
- **ACL for Billetto**: Custom error handling prevents API errors from leaking
- **TypeIDs**: Events use prefixed IDs (evt_xxx) for type safety

## Production Deployment

Before deploying to production:

1. Set proper environment variables for API keys
2. Configure production database
3. Set up proper authentication with Clerk
4. Enable SSL
5. Configure caching and background jobs
6. Set up monitoring and error reporting

Refer to the main README.md for detailed deployment instructions.
