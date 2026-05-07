#!/usr/bin/env ruby

# Test Sync Events functionality
require_relative 'config/environment'

puts "🔄 Testing Sync Events Integration"
puts "=" * 60

puts "\n📊 Before Sync:"
puts "  Events: #{Event.count}"
puts "  Event Store Events: #{Rails.configuration.event_store.read.count}"

puts "\n🚀 Running sync..."
begin
  result = Billetto::SyncEvents.new.call

  puts "\n✅ Sync Result:"
  puts "  Synced: #{result[:synced]} events"
  puts "  Source: #{result[:source]}"

  puts "\n📊 After Sync:"
  puts "  Events: #{Event.count}"
  puts "  Event Store Events: #{Rails.configuration.event_store.read.count}"

  puts "\n🎯 New Events Created:"
  Event.order(created_at: :desc).limit(5).each do |event|
    puts "  - #{event.title} (#{event.external_id})"
  end

  puts "\n" + "=" * 60
  puts "✅ Sync Test Completed Successfully!"

rescue => e
  puts "\n❌ Sync Failed:"
  puts "  Error: #{e.message}"
  puts "  Class: #{e.class}"
  puts "\n  Backtrace:"
  puts e.backtrace[0..5].map { |line| "    #{line}" }.join("\n")
  puts "\n" + "=" * 60
  exit 1
end
