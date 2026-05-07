# Events domain module
# Handles event voting functionality using event-driven architecture
module Events
  def self.subscriptions
    [
      # Add event handlers here when implemented
      # Example: VoteCountUpdater.subscriptions,
    ].compact.reduce(&:merge) || {}
  end
end
