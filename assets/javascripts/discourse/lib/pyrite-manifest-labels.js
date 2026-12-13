import { i18n } from "discourse-i18n";

const PERMISSION_ICONS = {
  "ui.view": "window-maximize",
  "ui.navigate": "route",
  "ui.notify": "bell",
  "file.read": "file-lines",
  "file.write": "file-pen",
  "board.read": "microchip",
  "board.write": "file-arrow-up",
  "editor.read": "code",
  "editor.write": "pen-to-square",
  "editor.keys": "keyboard",
  "persistence.read": "box-archive",
  "persistence.write": "floppy-disk",
  "tab.create": "square-plus",
  "tab.manage": "layer-group",
  "settings.read": "gear",
  "settings.write": "sliders",
  "serial.read": "plug",
  "serial.write": "paper-plane",
  "data.read": "palette",
  "data.write": "swatchbook",
  "dialog.show": "folder-open",
  "runtime.inspect": "memory",
};

// Product names, so they are not translated.
const PLATFORMS = {
  windows: { icon: "fab-windows", label: "Windows" },
  macos: { icon: "fab-apple", label: "macOS" },
  linux: { icon: "fab-linux", label: "Linux" },
  android: { icon: "fab-android", label: "Android" },
};

const SEVERITY_ICONS = {
  low: "circle-info",
  moderate: "circle-exclamation",
  high: "triangle-exclamation",
  critical: "radiation",
};

// Ids come from uploaded manifests, so unknown ones are shown as they are.
export function permissionLabel(id) {
  if (!Object.hasOwn(PERMISSION_ICONS, id)) {
    return { id, icon: "circle-question", label: id, known: false };
  }
  return {
    id,
    icon: PERMISSION_ICONS[id],
    label: i18n(`pyrite_extensions.permissions.${id}`),
    known: true,
  };
}

export function platformLabel(id) {
  return Object.hasOwn(PLATFORMS, id)
    ? { id, ...PLATFORMS[id], known: true }
    : { id, icon: "desktop", label: id, known: false };
}

export function severityLabel(severity) {
  return {
    icon: SEVERITY_ICONS[severity] ?? "circle-exclamation",
    label: i18n(`pyrite_extensions.severity.${severity}`),
  };
}

export function permissionLabels(ids) {
  return [...new Set(ids ?? [])].map(permissionLabel);
}

export function platformLabels(ids) {
  return [...new Set(ids ?? [])].map(platformLabel);
}

