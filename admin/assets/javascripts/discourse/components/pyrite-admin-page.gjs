import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { LinkTo } from "@ember/routing";
import { service } from "@ember/service";
import AdminConfigAreaEmptyList from "discourse/admin/components/admin-config-area-empty-list";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import discourseDebounce from "discourse/lib/debounce";
import { INPUT_DELAY } from "discourse/lib/environment";
import { searchParamsFromPath } from "discourse/lib/url";
import DButton from "discourse/ui-kit/d-button";
import DConditionalLoadingSpinner from "discourse/ui-kit/d-conditional-loading-spinner";
import DFilterControls from "discourse/ui-kit/d-filter-controls";
import dFormatDate from "discourse/ui-kit/helpers/d-format-date";
import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import PyriteStatusBadge from "discourse/plugins/discourse-pyrite-ide-extensions/discourse/components/pyrite-status-badge";

const BASE = "/pyrite/registry/admin/extensions";
const LEVELS = [
  "none",
  "notice",
  "deprecated",
  "advisory",
  "withdrawn",
  "delisted",
  "takedown",
];

// Staff view of every package; a row opens the package's moderation page.
export default class PyriteAdminPage extends Component {
  @service router;

  @tracked extensions = [];
  @tracked total = 0;
  @tracked pageSize = 30;
  @tracked page = 0;
  @tracked query = "";
  @tracked status = "all";
  @tracked loading = true;

  statusOptions = [
    { value: "all", label: i18n("pyrite_extensions.admin.all_statuses") },
    { value: "flagged", label: i18n("pyrite_extensions.admin.flagged") },
    ...LEVELS.map((value) => ({
      value,
      label: i18n(`pyrite_extensions.status.${value}`),
    })),
  ];

  constructor() {
    super(...arguments);

    const params = searchParamsFromPath(this.router.currentURL ?? "");
    this.query = params.get("filter") ?? "";
    const status = params.get("status");
    if (this.statusOptions.some((option) => option.value === status)) {
      this.status = status;
    }

    this.fetchPage(0);
  }

  get filtering() {
    return this.query !== "" || this.status !== "all";
  }

  get empty() {
    return !this.loading && !this.filtering && this.extensions.length === 0;
  }

  get paged() {
    return this.total > this.pageSize;
  }

  get hasPrevious() {
    return this.page > 0;
  }

  get hasNext() {
    return (this.page + 1) * this.pageSize < this.total;
  }

  get range() {
    return i18n("pyrite_extensions.admin.range", {
      from: this.page * this.pageSize + 1,
      to: this.page * this.pageSize + this.extensions.length,
      total: this.total,
    });
  }

  get rows() {
    return this.extensions.map((extension) => ({
      ...extension,
      flaggedReleases:
        extension.flagged_releases_count > 0 &&
        i18n("pyrite_extensions.admin.flagged_releases", {
          count: extension.flagged_releases_count,
        }),
    }));
  }

  get filterParams() {
    if (this.status === "flagged") {
      return { flagged: true };
    }
    return this.status === "all" ? {} : { level: this.status };
  }

  async fetchPage(page) {
    this.loading = true;
    try {
      const result = await ajax(`${BASE}.json`, {
        data: { q: this.query || undefined, ...this.filterParams, page },
      });
      this.extensions = result.extensions;
      this.total = result.meta.total;
      this.pageSize = result.meta.page_size;
      this.page = page;
    } catch (error) {
      popupAjaxError(error);
    } finally {
      this.loading = false;
    }
  }

  reload() {
    return this.fetchPage(0);
  }

  @action
  onTextFilterChange(event) {
    this.query = event.target?.value ?? "";
    discourseDebounce(this, this.reload, INPUT_DELAY);
  }

  @action
  onStatusChange(value) {
    this.status = value;
    return this.reload();
  }

  @action
  onResetFilters() {
    this.query = "";
    this.status = "all";
    return this.reload();
  }

  @action
  previous() {
    return this.fetchPage(this.page - 1);
  }

  @action
  next() {
    return this.fetchPage(this.page + 1);
  }

  <template>
    <div class="pyrite-admin__list">
      {{#if this.empty}}
        <AdminConfigAreaEmptyList
          @emptyLabel="pyrite_extensions.admin.no_results"
          class="pyrite-admin__empty"
        />
      {{else}}
        <DFilterControls
          @array={{this.extensions}}
          @dropdownOptions={{this.statusOptions}}
          @dropdownValue={{this.status}}
          @initialTextFilter={{this.query}}
          @textFilterQueryParam="filter"
          @dropdownFilterQueryParam="status"
          @inputPlaceholder={{i18n "pyrite_extensions.admin.search"}}
          @noResultsMessage={{i18n "pyrite_extensions.admin.no_matches"}}
          @onTextFilterChange={{this.onTextFilterChange}}
          @onDropdownFilterChange={{this.onStatusChange}}
          @onResetFilters={{this.onResetFilters}}
          @loading={{this.loading}}
        >
          <:content>
            <table class="d-table pyrite-admin__table">
              <thead class="d-table__header">
                <tr class="d-table__row">
                  <th class="d-table__header-cell">
                    {{i18n "pyrite_extensions.admin.plugin"}}
                  </th>
                  <th class="d-table__header-cell">
                    {{i18n "pyrite_extensions.admin.owner"}}
                  </th>
                  <th class="d-table__header-cell">
                    {{i18n "pyrite_extensions.manage.status"}}
                  </th>
                  <th class="d-table__header-cell">
                    {{i18n "pyrite_extensions.admin.releases"}}
                  </th>
                  <th class="d-table__header-cell">
                    {{i18n "pyrite_extensions.admin.updated"}}
                  </th>
                  <th class="d-table__header-cell"></th>
                </tr>
              </thead>
              <tbody class="d-table__body">
                {{#each this.rows as |extension|}}
                  <tr
                    class="d-table__row pyrite-admin__row"
                    data-ext-id={{extension.id}}
                  >
                    <td class="d-table__cell --overview">
                      <LinkTo
                        class="d-table__overview-link"
                        @route="adminPlugins.show.pyrite-registry.show"
                        @model={{extension.id}}
                      >
                        <div class="d-table__overview-name">
                          {{extension.name}}
                        </div>
                      </LinkTo>
                      <div class="d-table__overview-about pyrite-admin__id">
                        {{extension.id}}
                      </div>
                    </td>
                    <td class="d-table__cell --detail pyrite-admin__owner">
                      <div class="d-table__mobile-label">
                        {{i18n "pyrite_extensions.admin.owner"}}
                      </div>
                      {{extension.owner_username}}
                    </td>
                    <td class="d-table__cell --detail">
                      <div class="d-table__mobile-label">
                        {{i18n "pyrite_extensions.manage.status"}}
                      </div>
                      <PyriteStatusBadge
                        @level={{extension.moderation_level}}
                      />
                    </td>
                    <td class="d-table__cell --detail">
                      <div class="d-table__mobile-label">
                        {{i18n "pyrite_extensions.admin.releases"}}
                      </div>
                      <div class="d-table__value-wrapper">
                        <span class="pyrite-admin__releases-count">
                          {{extension.releases_count}}
                        </span>
                        {{#if extension.flaggedReleases}}
                          <span class="pyrite-admin__flagged-releases">
                            {{dIcon "triangle-exclamation"}}
                            {{extension.flaggedReleases}}
                          </span>
                        {{/if}}
                      </div>
                    </td>
                    <td class="d-table__cell --detail pyrite-admin__updated">
                      <div class="d-table__mobile-label">
                        {{i18n "pyrite_extensions.admin.updated"}}
                      </div>
                      {{dFormatDate extension.updated_at leaveAgo="true"}}
                    </td>
                    <td class="d-table__cell --controls">
                      <div class="d-table__cell-actions">
                        <DButton
                          class="btn-default btn-small pyrite-admin__review"
                          @label="pyrite_extensions.admin.review"
                          @route="adminPlugins.show.pyrite-registry.show"
                          @routeModels={{extension.id}}
                        />
                      </div>
                    </td>
                  </tr>
                {{/each}}
              </tbody>
            </table>

            {{#if this.paged}}
              <div class="pyrite-admin__pager">
                <span class="pyrite-admin__range">{{this.range}}</span>
                <DButton
                  class="btn-default btn-small pyrite-admin__previous"
                  @icon="chevron-left"
                  @title="pyrite_extensions.admin.previous"
                  @action={{this.previous}}
                  @disabled={{if this.hasPrevious false true}}
                />
                <DButton
                  class="btn-default btn-small pyrite-admin__next"
                  @icon="chevron-right"
                  @title="pyrite_extensions.admin.next"
                  @action={{this.next}}
                  @disabled={{if this.hasNext false true}}
                />
              </div>
            {{/if}}
          </:content>
        </DFilterControls>
      {{/if}}

      <DConditionalLoadingSpinner
        @condition={{if this.extensions.length false this.loading}}
      />
    </div>
  </template>
}
