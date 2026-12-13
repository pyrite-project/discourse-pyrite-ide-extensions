import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import Form from "discourse/components/form";
import { ajax } from "discourse/lib/ajax";
import { extractError } from "discourse/lib/ajax-error";
import DButton from "discourse/ui-kit/d-button";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { stagePackage } from "../lib/pyrite-upload";
import PyriteModerationModal from "./pyrite-moderation-modal";
import PyritePackageDropzone from "./pyrite-package-dropzone";
import PyritePermissionList from "./pyrite-permission-list";
import PyritePlatformList from "./pyrite-platform-list";
import PyriteSeverity from "./pyrite-severity";
import PyriteStatusBadge from "./pyrite-status-badge";

export default class PyriteManagePage extends Component {
  @service modal;

  @tracked extension = this.args.extension;
  @tracked staged = null;
  @tracked uploading = false;
  @tracked publishing = false;
  @tracked error = null;

  get extUrl() {
    return `/pyrite/registry/extensions/${this.extension.id}`;
  }

  get releases() {
    return this.extension.release_details;
  }

  get adminUrl() {
    return `/admin/plugins/discourse-pyrite-ide-extensions/registry/${this.extension.id}`;
  }

  get packageLevel() {
    return this.extension.moderation.level;
  }

  get packageFlagged() {
    return this.packageLevel !== "none";
  }

  get wrongPackage() {
    return this.staged && this.staged.manifest.id !== this.extension.id;
  }

  get canPublish() {
    return this.staged && !this.wrongPackage && !this.publishing;
  }

  async refresh() {
    this.extension = (await ajax(`${this.extUrl}.json`)).extension;
  }

  changeStatus(version, subject) {
    this.modal.show(PyriteModerationModal, {
      model: {
        extId: this.extension.id,
        version,
        subject,
        staff: this.extension.staff,
        onDone: () => this.refresh(),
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

  @action
  async pick(file) {
    if (!file) {
      return;
    }
    this.error = null;
    this.staged = null;
    this.uploading = true;
    try {
      this.staged = await stagePackage(file);
    } catch (e) {
      this.error = extractError(e);
    } finally {
      this.uploading = false;
    }
  }

  @action
  async publish({ changelog }) {
    this.error = null;
    this.publishing = true;
    try {
      await ajax(`${this.extUrl}/releases.json`, {
        type: "POST",
        data: {
          upload_id: this.staged.upload_id,
          changelog: changelog ?? "",
        },
      });
      this.staged = null;
      await this.refresh();
    } catch (e) {
      this.error = extractError(e);
    } finally {
      this.publishing = false;
    }
  }

  <template>
    <div class="pyrite-manage">
      <header class="pyrite-manage__header">
        <div class="pyrite-manage__heading">
          <h1 class="pyrite-manage__title">{{this.extension.name}}</h1>
          <span class="pyrite-manage__id">{{this.extension.id}}</span>
        </div>
        <div class="pyrite-manage__links">
          {{#if this.extension.topic_url}}
            <a class="pyrite-manage__topic" href={{this.extension.topic_url}}>
              {{dIcon "arrow-left"}}
              {{i18n "pyrite_extensions.manage.back_to_topic"}}
            </a>
          {{/if}}
          {{#if this.extension.staff}}
            <a class="pyrite-manage__admin" href={{this.adminUrl}}>
              {{dIcon "shield-halved"}}
              {{i18n "pyrite_extensions.admin.title"}}
            </a>
          {{/if}}
        </div>
      </header>

      {{#if this.error}}
        <div class="alert alert-error pyrite-manage__error" role="alert">
          {{this.error}}
        </div>
      {{/if}}

      <section class="pyrite-manage__section pyrite-manage__package">
        <div class="pyrite-manage__section-header">
          <h2>{{i18n "pyrite_extensions.manage.package"}}</h2>
          <DButton
            class="btn-default btn-small pyrite-manage__edit-package"
            @label="pyrite_extensions.manage.change_status"
            @action={{this.editPackage}}
          />
        </div>
        <div class="pyrite-manage__standing">
          <PyriteStatusBadge @level={{this.packageLevel}} />
          <PyriteSeverity @severity={{this.extension.moderation.severity}} />
        </div>
        {{#if this.packageFlagged}}
          <p class="pyrite-manage__message">
            {{this.extension.moderation.message}}
          </p>
        {{/if}}
      </section>

      <section class="pyrite-manage__section">
        <h2>{{i18n "pyrite_extensions.manage.releases"}}</h2>
        <table class="d-table pyrite-manage__releases">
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
                class="d-table__row pyrite-manage__release"
                data-version={{release.version}}
              >
                <td class="d-table__cell --overview">
                  <div class="d-table__overview-name">{{release.version}}</div>
                  {{#if release.moderation_message}}
                    <div class="d-table__overview-about pyrite-manage__message">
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
                <td class="d-table__cell --detail pyrite-manage__date">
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
                      class="btn-default btn-small pyrite-manage__edit-release"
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

      <section class="pyrite-manage__section pyrite-manage__new-release">
        <h2>{{i18n "pyrite_extensions.manage.new_release"}}</h2>
        <PyritePackageDropzone
          class="--compact pyrite-manage__dropzone"
          @onFile={{this.pick}}
        />
        {{#if this.uploading}}
          <div class="pyrite-manage__status" role="status">
            {{i18n "pyrite_extensions.wizard.checking"}}
          </div>
        {{/if}}
        {{#if this.staged}}
          <dl class="pyrite-wizard__summary">
            <dt>{{i18n "pyrite_extensions.wizard.id"}}</dt>
            <dd>{{this.staged.manifest.id}}</dd>
            <dt>{{i18n "pyrite_extensions.wizard.version"}}</dt>
            <dd>{{this.staged.manifest.version}}</dd>
            <dt>{{i18n "pyrite_extensions.wizard.platforms"}}</dt>
            <dd>
              <PyritePlatformList
                @platforms={{this.staged.manifest.platforms}}
              />
            </dd>
            <dt>{{i18n "pyrite_extensions.wizard.permissions"}}</dt>
            <dd>
              <PyritePermissionList
                @permissions={{this.staged.manifest.permissions}}
              />
            </dd>
          </dl>
          {{#if this.wrongPackage}}
            <div class="alert alert-error pyrite-manage__wrong-package">
              {{i18n "pyrite_extensions.manage.wrong_package"}}
            </div>
          {{/if}}
          <Form
            @onSubmit={{this.publish}}
            class="pyrite-manage__release-form"
            as |form|
          >
            <form.Field
              @name="changelog"
              @title={{i18n "pyrite_extensions.wizard.changelog"}}
              @type="textarea"
              @format="full"
              as |field|
            >
              <field.Control />
            </form.Field>
            <form.Actions>
              <form.Submit
                class="pyrite-manage__publish"
                @label="pyrite_extensions.wizard.publish"
                @disabled={{if this.canPublish false true}}
                @isLoading={{this.publishing}}
              />
            </form.Actions>
          </Form>
        {{/if}}
      </section>
    </div>
  </template>
}
