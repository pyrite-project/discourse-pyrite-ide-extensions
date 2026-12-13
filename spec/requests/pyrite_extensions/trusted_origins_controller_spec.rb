# frozen_string_literal: true

RSpec.describe PyriteExtensions::TrustedOriginsController do
  before { SiteSetting.pyrite_extensions_enabled = true }

  def fetch
    get "/pyrite/registry/trusted-origins.json"
    response.parsed_body
  end

  it "serves empty lists by default" do
    expect(fetch).to eq("trusted" => [], "blocked" => [], "updated_at" => nil)
    expect(response.status).to eq(200)
  end

  it "serves both lists normalized, to anonymous clients, with a public cache header" do
    freeze_time
    SiteSetting.pyrite_extensions_trusted_origins =
      "https://Forum.Example.org/|https://example.net:443/forum/|https://forum.example.org"
    SiteSetting.pyrite_extensions_blocked_origins = "https://evil.example:8443"

    body = fetch

    expect(body["trusted"]).to eq(%w[https://forum.example.org https://example.net/forum])
    expect(body["blocked"]).to eq(%w[https://evil.example:8443])
    expect(body["updated_at"]).to eq(Time.zone.now.utc.iso8601)
    expect(response.headers["Cache-Control"]).to include("public")
  end

  it "moves updated_at forward when either list changes" do
    freeze_time 2.days.ago
    SiteSetting.pyrite_extensions_trusted_origins = "https://a.example"
    first = fetch["updated_at"]

    unfreeze_time
    freeze_time
    SiteSetting.pyrite_extensions_blocked_origins = "https://b.example"

    expect(Time.zone.parse(fetch["updated_at"])).to be > Time.zone.parse(first)
  end

  it "keeps an origin that ended up on both lists blocked" do
    SiteSetting.set(:pyrite_extensions_blocked_origins, "https://both.example")
    SiteSetting.provider.save(:pyrite_extensions_trusted_origins, "https://both.example", SiteSetting.types[:list])
    SiteSetting.refresh!

    body = fetch

    expect(body["trusted"]).to eq([])
    expect(body["blocked"]).to eq(%w[https://both.example])
  end

  it "is unavailable when the plugin is disabled" do
    SiteSetting.pyrite_extensions_enabled = false

    get "/pyrite/registry/trusted-origins.json"

    expect(response.status).to eq(404)
  end

  it "stays public on sites that require login" do
    SiteSetting.login_required = true
    SiteSetting.pyrite_extensions_trusted_origins = "https://a.example"

    expect(fetch["trusted"]).to eq(%w[https://a.example])
  end
end
