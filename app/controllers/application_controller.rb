class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  helper_method :clerk_authenticated?, :current_user_id

  private

  def clerk_authenticated?
    session[:clerk_user_id].present?
  end

  def current_user_id
    session[:clerk_user_id]
  end
end
