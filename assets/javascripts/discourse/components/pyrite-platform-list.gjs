import dIcon from "discourse/ui-kit/helpers/d-icon";
import { platformLabels } from "../lib/pyrite-manifest-labels";

export default <template>
  <ul class="pyrite-chips pyrite-platform-list" ...attributes>
    {{#each (platformLabels @platforms) as |platform|}}
      <li
        class="pyrite-chips__chip {{unless platform.known '--raw'}}"
        data-platform={{platform.id}}
      >
        {{dIcon platform.icon}}
        <span>{{platform.label}}</span>
      </li>
    {{/each}}
  </ul>
</template>
