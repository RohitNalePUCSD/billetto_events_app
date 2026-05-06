# Central registry for all event subscriptions
class ApplicationSubscriptions
  def self.call(event_store)
    handlers.each do |event_class, handlers_list|
      handlers_list.each do |handler|
        event_store.subscribe(handler, to: [event_class])
      end
    end
  end

  def self.handlers
    top_level_subscriptions
      .merge(Events.subscriptions)
  end

  def self.top_level_subscriptions
    {}
  end
end
