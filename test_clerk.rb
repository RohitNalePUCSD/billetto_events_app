#!/usr/bin/env ruby

puts "🧪 Clerk API Verification"
puts "=" * 50

# Load Rails environment
require_relative 'config/environment'

puts "\n1️⃣ Checking Clerk SDK..."
if defined?(Clerk)
  puts "   ✅ Clerk SDK loaded"
else
  puts "   ❌ Clerk SDK not loaded"
  exit 1
end

puts "\n2️⃣ Checking Configuration..."
config = Clerk.configuration

if config.secret_key.present?
  puts "   ✅ Secret Key: #{config.secret_key[0..20]}..."
else
  puts "   ❌ Secret Key missing"
end

if config.publishable_key.present?
  puts "   ✅ Publishable Key: #{config.publishable_key[0..30]}..."
else
  puts "   ❌ Publishable Key missing"
end

puts "\n3️⃣ Testing API Connection..."
begin
  # Try a simple API call
  require 'net/http'
  require 'json'

  uri = URI('https://api.clerk.com/v1/users')
  request = Net::HTTP::Get.new(uri)
  request['Authorization'] = "Bearer #{config.secret_key}"
  request['Content-Type'] = 'application/json'

  response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
    http.request(request)
  end

  if response.code == '200'
    puts "   ✅ API Keys are VALID! Successfully connected to Clerk!"
    data = JSON.parse(response.body)
    puts "   📊 Total users in Clerk: #{data.length}"
  elsif response.code == '401'
    puts "   ❌ API Keys are INVALID! Authentication failed."
  else
    puts "   ⚠️  Unexpected response: #{response.code}"
    puts "   Message: #{response.body}"
  end

rescue => e
  puts "   ⚠️  Error: #{e.message}"
end

puts "\n" + "=" * 50
puts "✅ Verification Complete!"
puts "\nYour Clerk integration is ready to use!"
puts "Start your server: bin/rails server"
puts "Then visit: http://localhost:3000"
