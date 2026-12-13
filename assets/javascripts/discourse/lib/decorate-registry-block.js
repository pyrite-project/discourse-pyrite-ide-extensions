import { iconHTML } from "discourse/lib/icon-library";
import { permissionLabel, platformLabel } from "./pyrite-manifest-labels";

const INSTALL_LINK = 'a[href*="/pyrite/install/"]';
const PACKAGE_LINK =
  'a[href*="/pyrite/registry/extensions/"][href$="/package.pyrix"], a[href*="/pyrite/registry/extensions/"][href$="/package.zip"]';
const CALLOUT_MARKER = /^\[!(note|warning|danger)\]\s*/;
const ENTRIES = [
  ['[data-wrap="pyrite-permission"][data-id]', permissionLabel],
  ['[data-wrap="pyrite-platform"][data-id]', platformLabel],
];

// The registry-managed block is plain Markdown; this only upgrades how it looks in the browser.
export function decorateRegistryBlock(element, helper) {
  if (helper?.model?.post_number !== 1) {
    return;
  }

  element.querySelectorAll(INSTALL_LINK).forEach((link) => {
    link.classList.add(
      "btn",
      "btn-primary",
      "btn-small",
      "pyrite-install-link"
    );
    link.target = "_blank";
    link.rel = "noopener";
  });

  element.querySelectorAll(PACKAGE_LINK).forEach((link) => {
    link.classList.add("btn", "btn-default", "btn-small", "pyrite-package-link");
  });

  ENTRIES.forEach(([selector, describe]) => {
    element.querySelectorAll(selector).forEach((entry) => {
      const { id, icon, label, known } = describe(entry.dataset.id);
      const text = document.createElement("span");
      text.textContent = label;
      entry.replaceChildren(text);
      entry.insertAdjacentHTML("afterbegin", iconHTML(icon));
      entry.title = id;
      entry.classList.add("pyrite-chips__chip");
      entry.classList.toggle("--raw", !known);
    });
  });

  element.querySelectorAll("blockquote").forEach((quote) => {
    const text = quote.querySelector("p")?.firstChild;
    const marker =
      text?.nodeType === Node.TEXT_NODE && text.data.match(CALLOUT_MARKER);
    if (marker) {
      text.data = text.data.replace(CALLOUT_MARKER, "");
      quote.classList.add("pyrite-callout", `--${marker[1]}`);
    }
  });
}
