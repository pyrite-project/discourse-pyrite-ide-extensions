# frozen_string_literal: true

# name: discourse-pyrite-ide-extensions
# about: Plugin registry for Pyrite IDE extensions.
# version: 0.1.0
# authors: kainordherd
# url: https://github.com/pyrite-project/discourse-pyrite-ide-extensions

enabled_site_setting :pyrite_extensions_enabled
add_admin_route "pyrite_extensions.admin.title",
                "discourse-pyrite-ide-extensions",
                use_new_show_route: true
register_svg_icon "puzzle-piece"
# Manifest permissions, platforms, severities and license (lib/pyrite-manifest-labels.js).
%w[
  window-maximize route bell file-lines file-pen microchip file-arrow-up code pen-to-square
  keyboard box-archive floppy-disk square-plus layer-group gear sliders plug paper-plane palette
  swatchbook folder-open memory circle-question desktop fab-windows fab-apple fab-linux
  fab-android circle-info circle-exclamation triangle-exclamation radiation scale-balanced
].each { |icon| register_svg_icon icon }

gem 'semantic', '1.6.1'

register_asset 'stylesheets/pyrite-extensions.scss'

module ::PyriteExtensions
  PLUGIN_NAME = 'discourse-pyrite-ide-extensions'
end

require_relative 'lib/pyrite_extensions/engine'
require_relative 'lib/pyrite_extensions/sem_ver'
require_relative 'lib/pyrite_extensions/manifest_reader'
require_relative 'lib/pyrite_extensions/manifest'
require_relative 'lib/pyrite_extensions/package'
require_relative 'lib/pyrite_extensions/managed_block'
require_relative 'lib/pyrite_extensions/publishing'
require_relative 'lib/pyrite_extensions/registry_origins'

after_initialize do
  require_relative 'lib/pyrite_extensions/guardian_extensions'

  reloadable_patch { Guardian.prepend(PyriteExtensions::GuardianExtensions) }

  on(:site_setting_changed) do |name, _old_value, _new_value|
    PyriteExtensions::RegistryOrigins.touch! if PyriteExtensions::RegistryOrigins::SETTINGS.include?(name)
  end
end
