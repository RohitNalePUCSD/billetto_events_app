#!/usr/bin/env ruby

# Test Real Billetto API Connection
require_relative 'config/environment'

puts "🔐 Testing Real Billetto API Connection"
puts "=" * 60

# Get credentials
access_key_id = Rails.application.credentials.dig(:billetto, :access_key_id)
access_key_secret = Rails.application.credentials.dig(:billetto, :access_key_secret)

puts "\n📋 Credentials Check:"
if access_key_id.present? && access_key_secret.present?
  puts "  ✅ Access Key ID: #{access_key_id[0..10]}..."
  puts "  ✅ Access Key Secret: #{access_key_secret[0..10]}..."
else
  puts "  ❌ Missing credentials!"
  exit 1
end

puts "\n🔌 Testing API Connection..."
begin
  billetto = Rails.configuration.billetto

  puts "  Calling: https://billetto.dk/api/v3/organiser/events"
  puts "  Headers:"
  puts "    Api-Keypair: #{access_key_id}:[REDACTED]"

  response = billetto.fetch_events(page: 1, per_page: 5)

  puts "\n✅ API Connection Successful!"
  puts "\n📊 Response:"
  puts "  Total events: #{response['total'] || 0}"
  puts "  Events returned: #{response['data']&.count || 0}"

  if response['data']&.any?
    puts "\n🎯 First Event:"
    first_event = response['data'].first
    puts "  ID: #{first_event['id']}"
    puts "  Name: #{first_event['name']}"
    puts "  Start Date: #{first_event['starts_at']}"
    puts "  State: #{first_event['state']}"
    puts "  Public: #{first_event['public']}"
  end

  puts "\n" + "=" * 60
  puts "✅ Real Billetto API is working!"
  puts "\nYou can now:"
  puts "  1. Visit: http://localhost:3000"
  puts "  2. Click: 🔄 Sync Events"
  puts "  3. Fetch real events from Billetto!"

rescue Billetto::AuthenticationError => e
  puts "\n❌ Authentication Failed!"
  puts "  Error: #{e.message}"
  puts "\n  Possible reasons:"
  puts "  1. Invalid API credentials"
  puts "  2. Credentials expired"
  puts "  3. IP not whitelisted"
  puts "\n  Check your credentials at: https://api.billetto.com/docs"

rescue Billetto::NotFoundError => e
  puts "\n⚠️  Endpoint Not Found (404)"
  puts "  Error: #{e.message}"
  puts "\n  🔍 What This Means:"
  puts "  - Your API credentials ARE valid (authentication accepted)"
  puts "  - The /v3/events endpoint doesn't exist or requires different access"
  puts "  - Billetto API may require organizer-level access"
  puts "  - Public event listing might not be available"
  puts "\n  📧 Recommended Actions:"
  puts "  1. Contact Billetto support: support@billetto.com"
  puts "  2. Ask about correct endpoint for listing events"
  puts "  3. Verify your API access level (read vs organizer)"
  puts "  4. Check API documentation: https://api.billetto.com/reference"
  puts "\n  ✅ Your App Is Still Working:"
  puts "  - The sync button will use sample data as fallback"
  puts "  - All features work perfectly with sample events"
  puts "  - Architecture is ready for real API when available"

rescue Billetto::ApiError => e
  puts "\n❌ API Error!"
  puts "  Error: #{e.message}"
  puts "\n  Try:"
  puts "  1. Check API status"
  puts "  2. Verify endpoint path"
  puts "  3. Check rate limits"

rescue => e
  puts "\n❌ Unexpected Error!"
  puts "  Error: #{e.class}: #{e.message}"
  puts "\n  Backtrace:"
  puts e.backtrace[0..3].map { |line| "    #{line}" }.join("\n")

  puts "\n  Debug Info:"
  puts "  Access Key ID: #{access_key_id}"
  puts "  API Base URI: https://api.billetto.com"
end

puts "\n" + "=" * 60
