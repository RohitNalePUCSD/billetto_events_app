class ApplicationController < ActionController::Base
  # Disabled browser check for development/demo
  # allow_browser versions: :modern

  helper_method :clerk_authenticated?, :current_user_id, :current_user_email, :current_user_name

  private

  def clerk_authenticated?
    session[:clerk_user_id].present?
  end

  def current_user_id
    session[:clerk_user_id]
  end

  def current_user_email
    session[:clerk_user_email]
  end

  def current_user_name
    session[:clerk_user_name] || current_user_email || current_user_id
  end
end
