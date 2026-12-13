import { click, fillIn, render, settled } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import pretender, { response } from "discourse/tests/helpers/create-pretender";
import PyriteAdminPage from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/components/pyrite-admin-page";

const row = (id, overrides = {}) => ({
  id,
  name: id,
  owner_username: "ann",
  moderation_level: "none",
  releases_count: 2,
  flagged_releases_count: 0,
  updated_at: "2026-11-02T09:30:00.000Z",
  ...overrides,
});

module("Integration | Component | pyrite-admin-page", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.requests = [];
    this.total = 61;
    pretender.get("/pyrite/registry/admin/extensions.json", (request) => {
      this.requests.push(request.queryParams);
      return response({
        extensions: [
          row("alpha"),
          row("@my-org/beta", {
            name: "Beta",
            moderation_level: "deprecated",
            flagged_releases_count: 1,
          }),
        ],
        meta: { total: this.total, page_size: 30 },
      });
    });
  });

  test("lists every package with its standing and flagged releases", async function (assert) {
    await render(<template><PyriteAdminPage /></template>);

    assert.dom(".pyrite-admin__row").exists({ count: 2 });
    const beta = ".pyrite-admin__row[data-ext-id='@my-org/beta']";
    assert.dom(`${beta} .d-table__overview-name`).hasText("Beta");
    assert.dom(`${beta} .pyrite-admin__id`).hasText("@my-org/beta");
    assert.dom(`${beta} .pyrite-status.--warning`).hasText("Deprecated");
    assert.dom(`${beta} .pyrite-admin__flagged-releases`).hasText("1 flagged");
    assert.dom(`${beta} .pyrite-admin__flagged-releases .d-icon`).exists();
    assert
      .dom(
        ".pyrite-admin__row[data-ext-id='alpha'] .pyrite-admin__flagged-releases"
      )
      .doesNotExist();
    assert.dom(".pyrite-admin__row").doesNotIncludeText("(1)");
  });

  test("searches by text", async function (assert) {
    await render(<template><PyriteAdminPage /></template>);

    await fillIn(".d-filter-controls__input", "beta");
    await settled();

    assert.strictEqual(this.requests.at(-1).q, "beta");
    assert.strictEqual(this.requests.at(-1).page, "0");
  });

  test("filters by status", async function (assert) {
    await render(<template><PyriteAdminPage /></template>);

    await fillIn(".d-filter-controls__dropdown", "flagged");
    assert.strictEqual(this.requests.at(-1).flagged, "true");
    assert.strictEqual(this.requests.at(-1).level, undefined);

    await fillIn(".d-filter-controls__dropdown", "advisory");
    assert.strictEqual(this.requests.at(-1).level, "advisory");
    assert.strictEqual(this.requests.at(-1).flagged, undefined);

    await fillIn(".d-filter-controls__dropdown", "all");
    assert.strictEqual(this.requests.at(-1).level, undefined);
    assert.strictEqual(this.requests.at(-1).flagged, undefined);
  });

  test("pages through the list", async function (assert) {
    await render(<template><PyriteAdminPage /></template>);
    assert.dom(".pyrite-admin__range").hasText("1–2 of 61");
    assert.dom(".pyrite-admin__previous").isDisabled();
    assert.dom(".pyrite-admin__next").isNotDisabled();

    await click(".pyrite-admin__next");
    assert.strictEqual(this.requests.at(-1).page, "1");
    assert.dom(".pyrite-admin__previous").isNotDisabled();

    await click(".pyrite-admin__next");
    assert.strictEqual(this.requests.at(-1).page, "2");
    assert.dom(".pyrite-admin__next").isDisabled();
  });

  test("hides the pager when everything fits on one page", async function (assert) {
    this.total = 2;
    await render(<template><PyriteAdminPage /></template>);

    assert.dom(".pyrite-admin__pager").doesNotExist();
  });

  test("links each package to its moderation page", async function (assert) {
    await render(<template><PyriteAdminPage /></template>);

    assert
      .dom(".pyrite-admin__row[data-ext-id='alpha'] .pyrite-admin__review")
      .exists();
  });
});
