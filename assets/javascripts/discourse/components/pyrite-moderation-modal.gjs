import Component from "@glimmer/component";
import { action } from "@ember/object";
import DModal from "discourse/ui-kit/d-modal";
import { i18n } from "discourse-i18n";
import PyriteModerationForm from "./pyrite-moderation-form";

// model: { extId, version, subject, staff, onDone }; version is null for the package.
export default class PyriteModerationModal extends Component {
  @action
  async done() {
    this.args.closeModal();
    await this.args.model.onDone?.();
  }

  <template>
    <DModal
      @title={{i18n "pyrite_extensions.manage.change_status"}}
      @subtitle={{@model.subject}}
      @closeModal={{@closeModal}}
      class="pyrite-moderation-modal"
    >
      <:body>
        <PyriteModerationForm
          @extId={{@model.extId}}
          @version={{@model.version}}
          @staff={{@model.staff}}
          @onDone={{this.done}}
          @onCancel={{@closeModal}}
        />
      </:body>
    </DModal>
  </template>
}
