# frozen_string_literal: true

module PyriteExtensions
  class OriginListValidator
    def initialize(opts = {})
      @opts = opts
    end

    def valid_value?(value)
      entries = RegistryOrigins.entries(value)
      @error = nil
      @error = :invalid_origin if entries.any? { |entry| RegistryOrigins.normalize(entry).nil? }
      @error ||= :listed_twice if (RegistryOrigins.parse(value) & other_list).any?
      @error.nil?
    end

    def error_message
      I18n.t("site_settings.errors.pyrite_extensions_#{@error}")
    end

    private

    def other_list
      other = (RegistryOrigins::SETTINGS - [@opts[:name]&.to_sym]).first
      RegistryOrigins.parse(SiteSetting.get(other))
    end
  end
end
