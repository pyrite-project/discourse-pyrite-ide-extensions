# frozen_string_literal: true

RSpec.describe PyriteExtensions do
  locales_dir = File.expand_path("../../../config/locales", __dir__)
  plural_forms = %w[zero one two few many other]

  # Plural forms differ between languages, so a pluralized string counts as one key.
  flatten = ->(hash, prefix = nil) do
    hash.flat_map do |key, value|
      path = [prefix, key].compact.join(".")
      if value.is_a?(Hash) && (value.keys - plural_forms).any?
        flatten.call(value, path)
      else
        [path]
      end
    end
  end

  %w[client server].each do |kind|
    it "has the same #{kind} locale keys in English and Simplified Chinese" do
      en = YAML.safe_load_file(File.join(locales_dir, "#{kind}.en.yml"))["en"]
      zh = YAML.safe_load_file(File.join(locales_dir, "#{kind}.zh_CN.yml"))["zh_CN"]

      expect(flatten.call(zh).sort).to eq(flatten.call(en).sort)
    end
  end
end
