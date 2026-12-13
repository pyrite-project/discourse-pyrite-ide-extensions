# frozen_string_literal: true

RSpec.describe PyriteExtensions::RegistryOrigins do
  describe ".normalize" do
    {
      "https://forum.example.org" => "https://forum.example.org",
      " https://Forum.Example.ORG/ " => "https://forum.example.org",
      "https://example.org/forum/" => "https://example.org/forum",
      "https://example.org/Forum" => "https://example.org/Forum",
      "https://example.org:443" => "https://example.org",
      "https://example.org:8443/a/b" => "https://example.org:8443/a/b",
    }.each do |input, expected|
      it "turns #{input.inspect} into #{expected}" do
        expect(described_class.normalize(input)).to eq(expected)
      end
    end

    [
      "http://forum.example.org",
      "forum.example.org",
      "https://",
      "https://user:pass@example.org",
      "https://example.org/?a=1",
      "https://example.org/#top",
      "https://example.org/../etc",
      "https://example.org/a b",
      "ftp://example.org",
      "",
    ].each do |input|
      it "rejects #{input.inspect}" do
        expect(described_class.normalize(input)).to be_nil
      end
    end
  end

  describe "site setting validation" do
    it "rejects entries that are not https registry origins" do
      expect {
        SiteSetting.pyrite_extensions_trusted_origins = "https://ok.example|http://plain.example"
      }.to raise_error(Discourse::InvalidParameters, /https address/)
    end

    it "rejects a registry that is already on the other list" do
      SiteSetting.pyrite_extensions_blocked_origins = "https://bad.example"

      expect { SiteSetting.pyrite_extensions_trusted_origins = "https://BAD.example/" }.to raise_error(
        Discourse::InvalidParameters,
        /both trusted and blocked/,
      )
    end

    it "accepts a valid list" do
      SiteSetting.pyrite_extensions_trusted_origins = "https://a.example|https://b.example/forum"

      expect(described_class.trusted).to eq(%w[https://a.example https://b.example/forum])
    end
  end
end
