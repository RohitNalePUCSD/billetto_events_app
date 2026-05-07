# Configure Clerk SDK
# Now using ENV variables instead of Rails credentials for better security
Clerk.configure do |c|
  c.secret_key = ENV.fetch('CLERK_SECRET_KEY')
  c.publishable_key = ENV.fetch('CLERK_PUBLISHABLE_KEY')
end
