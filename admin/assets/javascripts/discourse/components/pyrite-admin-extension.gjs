import Component from "@glimmer/component";
import { action } from "@ember/object";
import { service } from "@ember/service";
import BackButton from "discourse/components/back-button";
import DBreadcrumbsItem from "discourse/ui-kit/d-breadcrumbs-item";
import DButton from "discourse/ui-kit/d-button";
import DPageSubheader from "discourse/ui-kit/d-page-subheader";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import PyriteModerationModal from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/components/pyrite-moderation-modal";
import PyriteSeverity from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/components/pyrite-severity";
import PyriteStatusBadge from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/components/pyrite-status-badge";

const REGISTRY_PATH = "/admin/plugins/discourse-pyrite-ide-extensions/registry";

// Staff moderation page of one package: its releases, the audit trail, and
// setting the standing of the package or of one of its releases.
export default class PyriteAdminExtension extends Component {
  @service modal;
  @service router;

  get extension() {
    return this.args.extension;
  }

  get path() {
    return `${REGISTRY_PATH}/${this.extension.id}`;
  }

  get topicUrl() {
    return this.extension.topic_id && `/t/${this.extension.topic_id}`;
  }

  get flagged() {
    return this.extension.moderation_level !== "none";
  }

  get releases() {
    return this.extension.releases ?? [];
  }

  get events() {
    return this.extension.events ?? [];
  }

  changeStatus(version, subject) {
    this.modal.show(PyriteModerationModal, {
      model: {
        extId: this.extension.id,
        version,
        subject,
        staff: true,
        onDone: () => this.router.refresh(),
      },
    });
  }

  @action
  editPackage() {
    this.changeStatus(null, this.extension.name);
  }

  @action
  editRelease(version) {
    this.changeStatus(version, version);
  }

  <template>
    <DBreadcrumbsItem @path={{this.path}} @label={{this.extension.name}} />

    <div class="pyrite-admin-extension" data-ext-id={{this.extension.id}}>
      <BackButton
        @label="pyrite_extensions.admin.title"
        @route="adminPlugins.show.pyrite-registry.index"
      />

      <DPageSubheader @titleLabel={{this.extension.name}}>
        <:actions as |actions|>
          {{#if this.topicUrl}}
            <DButton
              class="btn-default btn-small d-page-action-button pyrite-admin-extension__topic"
              @href={{this.topicUrl}}
              @label="pyrite_extensions.admin.view_topic"
            />
          {{/if}}
          <actions.Primary
            class="pyrite-admin-extension__edit-package"
            @label="pyrite_extensions.manage.change_status"
            @action={{this.editPackage}}
          />
        </:actions>
      </DPageSubheader>

      <div class="pyrite-admin-extension__meta">
        <PyriteStatusBadge @level={{this.extension.moderation_level}} />
        <PyriteSeverity @severity={{this.extension.moderation_severity}} />
        <span class="pyrite-admin-extension__id">
          {{dIcon "puzzle-piece"}}
          {{this.extension.id}}
        </span>
        <span class="pyrite-admin-extension__owner">
          {{dIcon "user"}}
          {{this.extension.owner_username}}
        </span>
      </div>

      {{#if this.flagged}}
        {{#if this.extension.moderation_message}}
          <div class="alert alert-info pyrite-admin-extension__message">
            {{this.extension.moderation_message}}
          </div>
        {{/if}}
      {{/if}}

      {{#if this.extension.summary}}
        <p class="pyrite-admin-extension__summary">
          {{this.extension.summary}}
        </p>
      {{/if}}

      <section class="pyrite-admin-extension__section">
        <h3>{{i18n "pyrite_extensions.manage.releases"}}</h3>
        <table class="d-table pyrite-admin-extension__releases">
          <thead class="d-table__header">
            <tr class="d-table__row">
              <th class="d-table__header-cell">
                {{i18n "pyrite_extensions.manage.version"}}
              </th>
              <th class="d-table__header-cell">
                {{i18n "pyrite_extensions.manage.status"}}
              </th>
              <th class="d-table__header-cell">
                {{i18n "pyrite_extensions.manage.published"}}
              </th>
              <th class="d-table__header-cell">
                {{i18n "pyrite_extensions.manage.downloads"}}
              </th>
              <th class="d-table__header-cell"></th>
            </tr>
          </thead>
          <tbody class="d-table__body">
            {{#each this.releases as |release|}}
              <tr
                class="d-table__row pyrite-admin__release"
                data-version={{release.version}}
              >
                <td class="d-table__cell --overview">
                  <div class="d-table__overview-name">{{release.version}}</div>
                  {{#if release.moderation_message}}
                    <div class="d-table__overview-about">
                      {{release.moderation_message}}
                    </div>
                  {{/if}}
                </td>
                <td class="d-table__cell --detail">
                  <div class="d-table__mobile-label">
                    {{i18n "pyrite_extensions.manage.status"}}
                  </div>
                  <div class="d-table__value-wrapper">
                    <PyriteStatusBadge @level={{release.moderation_level}} />
                    <PyriteSeverity @severity={{release.moderation_severity}} />
                  </div>
                </td>
                <td class="d-table__cell --detail pyrite-admin__nowrap">
                  <div class="d-table__mobile-label">
                    {{i18n "pyrite_extensions.manage.published"}}
                  </div>
                  {{dFormatDate release.published_at leaveAgo="true"}}
                </td>
                <td class="d-table__cell --detail">
                  <div class="d-table__mobile-label">
                    {{i18n "pyrite_extensions.manage.downloads"}}
                  </div>
                  {{release.downloads_count}}
                </td>
                <td class="d-table__cell --controls">
                  <div class="d-table__cell-actions">
                    <DButton
                      class="btn-default btn-small pyrite-admin__edit-release"
                      @label="pyrite_extensions.manage.change_status"
                      @action={{this.editRelease}}
                      @actionParam={{release.version}}
                    />
                  </div>
                </td>
              </tr>
            {{/each}}
          </tbody>
        </table>
      </section>

      <section class="pyrite-admin-extension__section">
        <h3>{{i18n "pyrite_extensions.admin.history"}}</h3>
        {{#if this.events.length}}
          <table class="d-table pyrite-admin-extension__history">
            <thead class="d-table__header">
              <tr class="d-table__row">
                <th class="d-table__header-cell">
                  {{i18n "pyrite_extensions.admin.change"}}
                </th>
                <th class="d-table__header-cell">
                  {{i18n "pyrite_extensions.admin.scope"}}
                </th>
                <th class="d-table__header-cell">
                  {{i18n "pyrite_extensions.admin.by"}}
                </th>
                <th class="d-table__header-cell">
                  {{i18n "pyrite_extensions.admin.date"}}
                </th>
              </tr>
            </thead>
            <tbody class="d-table__body">
              {{#each this.events as |event|}}
                <tr class="d-table__row pyrite-admin__event">
                  <td class="d-table__cell --overview">
                    <div class="d-table__value-wrapper">
                      <PyriteStatusBadge @level={{event.level}} />
                      <PyriteSeverity @severity={{event.severity}} />
                    </div>
                    {{#if event.public_message}}
                      <div class="d-table__overview-about">
                        {{event.public_message}}
                      </div>
                    {{/if}}
                    {{#if event.internal_note}}
                      <div class="d-table__overview-about pyrite-admin__note">
                        {{dIcon "lock"}}
                        <span>{{event.internal_note}}</span>
                      </div>
                    {{/if}}
                  </td>
                  <td class="d-table__cell --detail">
                    <div class="d-table__mobile-label">
                      {{i18n "pyrite_extensions.admin.scope"}}
                    </div>
                    {{#if event.version}}
                      <span class="pyrite-admin__version">
                        {{event.version}}
                      </span>
                    {{else}}
                      {{i18n "pyrite_extensions.manage.package"}}
                    {{/if}}
                  </td>
                  <td class="d-table__cell --detail">
                    <div class="d-table__mobile-label">
                      {{i18n "pyrite_extensions.admin.by"}}
                    </div>
                    {{event.actor_username}}
                  </td>
                  <td class="d-table__cell --detail pyrite-admin__nowrap">
                    <div class="d-table__mobile-label">
                      {{i18n "pyrite_extensions.admin.date"}}
                    </div>
                    {{dFormatDate event.created_at leaveAgo="true"}}
                  </td>
                </tr>
              {{/each}}
            </tbody>
          </table>
        {{else}}
          <p class="pyrite-admin-extension__no-history">
            {{i18n "pyrite_extensions.admin.no_history"}}
          </p>
        {{/if}}
      </section>
    </div>
  </template>
}
