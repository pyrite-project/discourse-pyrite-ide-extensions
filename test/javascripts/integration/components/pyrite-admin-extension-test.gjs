import { click, render } from "@ember/test-helpers";
import { module, test } from "qunit";
import ModalContainer from "discourse/components/modal-container";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import pretender, { response } from "discourse/tests/helpers/create-pretender";
import formKit from "discourse/tests/helpers/form-kit-helper";
import PyriteAdminExtension from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/components/pyrite-admin-extension";

const extension = {
  id: "@my-org/beta",
  name: "Beta",
  owner_username: "ann",
  topic_id: 7,
  moderation_level: "deprecated",
  moderation_message: "old",
  releases: [
    {
      version: "1.0.0",
      published_at: "2026-10-01T10:00:00.000Z",
      downloads_count: 3,
      moderation_level: "advisory",
      moderation_severity: "high",
      moderation_message: "Reads files",
    },
  ],
  events: [
    {
      id: 1,
      created_at: "2026-11-02T09:30:00.000Z",
      actor_username: "mod",
      version: "1.0.0",
      level: "advisory",
      severity: "high",
      public_message: "Reads files",
      internal_note: "Two reports",
    },
    {
      id: 2,
      created_at: "2026-11-01T09:30:00.000Z",
      actor_username: "mod",
      version: null,
      level: "deprecated",
      public_message: "old",
    },
  ],
};

module("Integration | Component | pyrite-admin-extension", function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    this.refreshes = 0;
    this.owner.lookup("service:router").refresh = () => this.refreshes++;
  });

  test("shows the package, its releases and its history", async function (assert) {
    await render(
      <template><PyriteAdminExtension @extension={{extension}} /></template>
    );

    assert.dom(".d-page-subheader__title").hasText("Beta");
    assert.dom(".pyrite-admin-extension__id").hasText("@my-org/beta");
    assert.dom(".pyrite-admin-extension__owner").hasText("ann");
    assert
      .dom(".pyrite-admin-extension__meta .pyrite-status")
      .hasText("Deprecated");
    assert.dom(".pyrite-admin-extension__message").hasText("old");
    assert.dom(".pyrite-admin-extension__topic").hasAttribute("href", "/t/7");

    assert.dom(".pyrite-admin__release").exists({ count: 1 });
    assert.dom(".pyrite-admin__release").includesText("Reads files");
    assert
      .dom(".pyrite-admin__release .pyrite-severity.--high")
      .hasText("High");

    assert.dom(".pyrite-admin__event").exists({ count: 2 });
    assert.dom(".pyrite-admin__event").includesText("mod");
    assert.dom(".pyrite-admin__note").hasText("Two reports");
    assert.dom(".pyrite-admin__note .d-icon").exists();
    assert.dom(".pyrite-admin__event:last-child").includesText("Package");
  });

  test("sets a release's status in a modal and refreshes the page", async function (assert) {
    let body;
    pretender.post(
      "/pyrite/registry/extensions/@my-org/beta/moderation.json",
      (request) => {
        body = new URLSearchParams(request.requestBody);
        return response({ success: "OK" });
      }
    );
    await render(
      <template>
        <PyriteAdminExtension @extension={{extension}} />
        <ModalContainer />
      </template>
    );

    await click(".pyrite-admin__edit-release");
    assert
      .dom(".pyrite-moderation-modal .d-modal__subtitle-text")
      .hasText("1.0.0");
    assert.dom(".pyrite-moderation-form [data-name='internal_note']").exists();

    await formKit(".pyrite-moderation-form").field("level").select("withdrawn");
    await formKit(".pyrite-moderation-form")
      .field("public_message")
      .fillIn("Broken build");
    await formKit(".pyrite-moderation-form").submit();

    assert.strictEqual(body.get("version"), "1.0.0");
    assert.strictEqual(body.get("level"), "withdrawn");
    assert.strictEqual(body.get("public_message"), "Broken build");
    assert.strictEqual(this.refreshes, 1, "the page reloads");
    assert.dom(".pyrite-moderation-modal").doesNotExist("the modal closes");
  });

  test("sets the status of the whole package, including delisting", async function (assert) {
    let body;
    pretender.post(
      "/pyrite/registry/extensions/@my-org/beta/moderation.json",
      (request) => {
        body = new URLSearchParams(request.requestBody);
        return response({ success: "OK" });
      }
    );
    await render(
      <template>
        <PyriteAdminExtension @extension={{extension}} />
        <ModalContainer />
      </template>
    );

    await click(".pyrite-admin-extension__edit-package");
    assert
      .dom(".pyrite-moderation-modal .d-modal__subtitle-text")
      .hasText("Beta");

    await formKit(".pyrite-moderation-form").field("level").select("delisted");
    await formKit(".pyrite-moderation-form")
      .field("public_message")
      .fillIn("Spam");
    await formKit(".pyrite-moderation-form").submit();

    assert.strictEqual(body.get("level"), "delisted");
    assert.notOk(
      body.has("version") && body.get("version"),
      "no version for a package"
    );
  });
});
