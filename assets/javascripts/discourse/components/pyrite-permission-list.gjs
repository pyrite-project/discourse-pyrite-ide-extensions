import dIcon from "discourse/ui-kit/helpers/d-icon";
import { i18n } from "discourse-i18n";
import { permissionLabels } from "../lib/pyrite-manifest-labels";

export default <template>
  <ul class="pyrite-chips pyrite-permission-list" ...attributes>
    {{#each (permissionLabels @permissions) as |permission|}}
      <li
        class="pyrite-chips__chip {{unless permission.known '--raw'}}"
        title={{permission.id}}
        data-permission={{permission.id}}
      >
        {{dIcon permission.icon}}
        <span>{{permission.label}}</span>
      </li>
    {{else}}
      <li class="pyrite-chips__chip --empty">
        {{i18n "pyrite_extensions.wizard.none"}}
      </li>
    {{/each}}
  </ul>
</template>
