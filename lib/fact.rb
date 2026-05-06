# Base class for domain events
class Fact < RailsEventStore::Event
  def self.strict(data:, metadata: {})
    # Validate against schema if defined
    if const_defined?(:SCHEMA)
      schema = self::SCHEMA
      data.each do |key, value|
        expected_type = schema[key]
        unless value.is_a?(expected_type) || value.nil?
          raise TypeError, "Expected #{key} to be #{expected_type}, got #{value.class}"
        end
      end
    end

    new(data: data, metadata: metadata)
  end

  def stream_names
    ["$all"]
  end
end
