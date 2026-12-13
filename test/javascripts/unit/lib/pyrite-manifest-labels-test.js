import { module, test } from "qunit";
import {
  permissionLabel,
  permissionLabels,
  platformLabel,
  severityLabel,
} from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/lib/pyrite-manifest-labels";

module("Unit | Utility | pyrite-manifest-labels", function () {
  test("describes known permissions with an icon and a phrase", function (assert) {
    assert.deepEqual(permissionLabel("serial.write"), {
      id: "serial.write",
      icon: "paper-plane",
      label: "Send to serial port and REPL",
      known: true,
    });
  });

  test("shows unknown permission ids as they are", function (assert) {
    for (const id of ["future.thing", "constructor", "ui", ""]) {
      const label = permissionLabel(id);
      assert.strictEqual(label.label, id);
      assert.false(label.known);
    }
  });

  test("drops duplicate permissions and tolerates a missing list", function (assert) {
    assert.deepEqual(
      permissionLabels(["ui.view", "ui.view"]).map((entry) => entry.id),
      ["ui.view"]
    );
    assert.deepEqual(permissionLabels(undefined), []);
  });

  test("names platforms with their OS icon", function (assert) {
    assert.deepEqual(
      ["windows", "macos", "linux", "android"].map((id) => [
        platformLabel(id).icon,
        platformLabel(id).label,
      ]),
      [
        ["fab-windows", "Windows"],
        ["fab-apple", "macOS"],
        ["fab-linux", "Linux"],
        ["fab-android", "Android"],
      ]
    );
    assert.strictEqual(platformLabel("beos").label, "beos");
  });

  test("gives each severity an icon", function (assert) {
    assert.deepEqual(severityLabel("critical"), {
      icon: "radiation",
      label: "Critical",
    });
  });
});
