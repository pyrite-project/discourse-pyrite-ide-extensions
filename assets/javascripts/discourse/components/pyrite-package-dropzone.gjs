import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";

// Drop target and file picker for a .pyrix or .zip package; calls @onFile.
export default class PyritePackageDropzone extends Component {
  @tracked dragging = false;

  @action
  dragOver(event) {
    event.preventDefault();
    this.dragging = true;
  }

  @action
  dragLeave() {
    this.dragging = false;
  }

  @action
  drop(event) {
    event.preventDefault();
    this.dragging = false;
    this.args.onFile(event.dataTransfer.files[0]);
  }

  @action
  pick(event) {
    this.args.onFile(event.target.files[0]);
    event.target.value = "";
  }

  <template>
    <label
      class="pyrite-dropzone {{if this.dragging '--dragging'}}"
      {{on "dragover" this.dragOver}}
      {{on "dragleave" this.dragLeave}}
      {{on "drop" this.drop}}
      ...attributes
    >
      {{dIcon "upload"}}
      <span>{{i18n "pyrite_extensions.wizard.drop_package"}}</span>
      <input
        type="file"
        accept=".pyrix,.zip"
        class="pyrite-dropzone__file"
        {{on "change" this.pick}}
      />
    </label>
  </template>
}
