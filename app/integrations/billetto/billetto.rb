# Billetto integration module (Anti-Corruption Layer)
module Billetto
  # Custom error classes to prevent external errors from leaking
  class Error < StandardError; end
  class ApiError < Error; end
  class AuthenticationError < Error; end
  class ValidationError < Error; end
  class NotFoundError < Error; end

  def self.subscriptions
    {}  # No event subscriptions for this integration
  end
end
