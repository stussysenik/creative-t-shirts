# frozen_string_literal: true

# Loads white-label brand configuration from config/white_label.yml
# Access anywhere via WhiteLabel.config (e.g., WhiteLabel.config.brand.name)
module WhiteLabel
  class Config
    attr_reader :data

    def initialize(hash)
      @data = hash
      hash.each do |key, value|
        define_accessor(key, value)
      end
    end

    def method_missing(method, *args)
      nil
    end

    def respond_to_missing?(method, include_private = false)
      true
    end

    private

    def define_accessor(key, value)
      val = value.is_a?(Hash) ? Config.new(value) : value
      define_singleton_method(key) { val }
    end
  end

  def self.config
    @config ||= Config.new(
      YAML.load_file(Rails.root.join("config", "white_label.yml"))
    )
  end

  def self.reload!
    @config = nil
    config
  end
end
