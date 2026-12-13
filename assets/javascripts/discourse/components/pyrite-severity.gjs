import dIcon from "discourse/ui-kit/helpers/d-icon";
import { severityLabel } from "../lib/pyrite-manifest-labels";

export default <template>
  {{#if @severity}}
    {{#let (severityLabel @severity) as |severity|}}
      <span class="pyrite-severity --{{@severity}}">
        {{dIcon severity.icon}}
        {{severity.label}}
      </span>
    {{/let}}
  {{/if}}
</template>
