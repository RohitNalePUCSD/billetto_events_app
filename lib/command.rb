# Command pattern implementation
module Command
  def self.included(base)
    base.include ActiveModel::Model
    base.include ActiveModel::Validations
    base.include ActiveModel::Attributes
  end

  module Executable
    def self.included(base)
      base.include Command
    end

    def call
      raise NotImplementedError, "#{self.class} must implement #call"
    end

    private

    def event_store
      Rails.configuration.event_store
    end

    def command_bus
      Rails.application.command_bus
    end
  end

  module Handler
    def self.included(base)
      base.extend ClassMethods
    end

    module ClassMethods
      def handles(command_class, method_name)
        @command_handlers ||= {}
        @command_handlers[command_class] = method_name
      end

      def command_handlers
        @command_handlers || {}
      end
    end

    private

    def event_store
      Rails.configuration.event_store
    end

    def command_bus
      Rails.application.command_bus
    end
  end
end
