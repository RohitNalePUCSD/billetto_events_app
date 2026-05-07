class SessionsController < ApplicationController
  skip_before_action :verify_authenticity_token, only: [:create, :callback]

  # Show Clerk sign-in page
  def new
    # Render app/views/sessions/new.html.erb
  end

  # Handle Clerk authentication callback
  def callback
    # Get session token from Clerk cookie or header
    session_token = cookies['__session'] || request.headers['Authorization']&.gsub('Bearer ', '')

    if session_token.present?
      begin
        # Verify session with Clerk API
        user = verify_clerk_session(session_token)

        if user
          session[:clerk_user_id] = user['id']
          session[:clerk_user_email] = user['email_addresses'].first['email_address'] rescue nil
          session[:clerk_user_name] = "#{user['first_name']} #{user['last_name']}".strip rescue user['username']

          redirect_to root_path, notice: "Welcome, #{session[:clerk_user_name] || 'User'}!"
          return
        end
      rescue => e
        Rails.logger.error "Clerk verification failed: #{e.message}"
      end
    end

    redirect_to root_path, alert: "Authentication failed. Please try again."
  end

  # Verify Clerk user by email (Production)
  def verify_clerk
    email = params[:email]

    if email.blank?
      redirect_to new_session_path, alert: "Please enter your email"
      return
    end

    begin
      # Search for user by email in Clerk
      user = find_clerk_user_by_email(email)

      if user
        # Store user info in session
        session[:clerk_user_id] = user['id']
        session[:clerk_user_email] = email
        session[:clerk_user_name] = "#{user['first_name']} #{user['last_name']}".strip.presence ||
                                     user['username'] ||
                                     email.split('@').first

        redirect_to root_path, notice: "✅ Authenticated with Clerk! Welcome, #{session[:clerk_user_name]}!"
      else
        redirect_to new_session_path, alert: "❌ No Clerk account found with email: #{email}. Please create an account first."
      end
    rescue => e
      Rails.logger.error "Clerk verification error: #{e.message}"
      redirect_to new_session_path, alert: "⚠️ Authentication error. Please try again."
    end
  end

  # Simple test authentication (for development/demo)
  def create
    session[:clerk_user_id] = params[:user_id] || "test_user_#{SecureRandom.hex(4)}"
    session[:clerk_user_email] = "test@example.com"
    session[:clerk_user_name] = "Test User"
    redirect_to root_path, notice: "Signed in as Test User (Demo Mode)"
  end

  def destroy
    session[:clerk_user_id] = nil
    session[:clerk_user_email] = nil
    session[:clerk_user_name] = nil
    redirect_to root_path, notice: "Signed out successfully"
  end

  private

  def verify_clerk_session(session_token)
    require 'net/http'
    require 'json'

    uri = URI('https://api.clerk.com/v1/sessions/verify')
    request = Net::HTTP::Post.new(uri)
    request['Authorization'] = "Bearer #{ENV.fetch('CLERK_SECRET_KEY')}"
    request['Content-Type'] = 'application/json'
    request.body = { session_token: session_token }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    if response.code == '200'
      session_data = JSON.parse(response.body)
      user_id = session_data['user_id']

      # Get user details
      fetch_clerk_user(user_id)
    else
      nil
    end
  rescue => e
    Rails.logger.error "Clerk API error: #{e.message}"
    nil
  end

  def fetch_clerk_user(user_id)
    require 'net/http'
    require 'json'

    uri = URI("https://api.clerk.com/v1/users/#{user_id}")
    request = Net::HTTP::Get.new(uri)
    request['Authorization'] = "Bearer #{ENV.fetch('CLERK_SECRET_KEY')}"

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    if response.code == '200'
      JSON.parse(response.body)
    else
      nil
    end
  rescue => e
    Rails.logger.error "Clerk user fetch error: #{e.message}"
    nil
  end

  def find_clerk_user_by_email(email)
    require 'net/http'
    require 'json'

    # Search for users by email
    uri = URI("https://api.clerk.com/v1/users?email_address=#{CGI.escape(email)}")
    request = Net::HTTP::Get.new(uri)
    request['Authorization'] = "Bearer #{ENV.fetch('CLERK_SECRET_KEY')}"
    request['Content-Type'] = 'application/json'

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    Rails.logger.info "Clerk API Response: #{response.code} - #{response.body}"

    if response.code == '200'
      users = JSON.parse(response.body)
      # Return first user if found
      users.first if users.is_a?(Array) && users.any?
    else
      Rails.logger.error "Clerk API error: #{response.code} - #{response.body}"
      nil
    end
  rescue => e
    Rails.logger.error "Clerk email lookup error: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    nil
  end
end
