# frozen_string_literal: true

module PyriteExtensions
  # Other registries this site vouches for (trusted) or warns against (blocked). The IDE
  # reads these lists only from its built-in registry and keeps a local copy.
  module RegistryOrigins
    TRUSTED_SETTING = :pyrite_extensions_trusted_origins
    BLOCKED_SETTING = :pyrite_extensions_blocked_origins
    SETTINGS = [TRUSTED_SETTING, BLOCKED_SETTING].freeze
    UPDATED_AT_KEY = 'registry_origins_updated_at'
    PATH = %r{\A(?:/[A-Za-z0-9_~-][A-Za-z0-9._~-]*)*\z}

    module_function

    # "https://Forum.Example.org:443/sub/" -> "https://forum.example.org/sub". Anything other
    # than an https origin with an optional sub-folder path is rejected.
    def normalize(value)
      uri = URI.parse(value.to_s.strip)
      return unless uri.is_a?(URI::HTTPS) && uri.host.present?
      return if uri.userinfo || uri.query || uri.fragment

      path = uri.path.sub(%r{/+\z}, '')
      return unless path.match?(PATH)

      port = uri.port == uri.default_port ? '' : ":#{uri.port}"
      "https://#{uri.host.downcase}#{port}#{path}"
    rescue URI::InvalidURIError
      nil
    end

    def parse(list)
      entries(list).filter_map { |entry| normalize(entry) }.uniq
    end

    def entries(list)
      list.to_s.split('|').map(&:strip).reject(&:blank?)
    end

    def blocked
      parse(SiteSetting.get(BLOCKED_SETTING))
    end

    # A site on both lists stays blocked.
    def trusted
      parse(SiteSetting.get(TRUSTED_SETTING)) - blocked
    end

    # The stored time also covers a list reset to its default, which deletes the setting's row.
    def updated_at
      stored = PluginStore.get(PLUGIN_NAME, UPDATED_AT_KEY).presence&.then { |time| Time.zone.parse(time) }
      saved = ::SiteSetting.where(name: SETTINGS.map(&:to_s)).maximum(:updated_at)
      [stored, saved].compact.max
    end

    def touch!
      PluginStore.set(PLUGIN_NAME, UPDATED_AT_KEY, Time.zone.now.iso8601(3))
    end
  end
end
