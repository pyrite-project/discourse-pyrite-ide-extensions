import { concat } from "@ember/helper";
import { i18n } from "discourse-i18n";

// Core's status-label: green when available, amber for soft warnings, red when
// people should stay away.
const VARIANTS = {
  none: "--success",
  notice: "--warning",
  deprecated: "--warning",
  advisory: "--critical",
  withdrawn: "--critical",
  delisted: "--critical",
  takedown: "--critical",
};

const variant = (level) => VARIANTS[level] ?? "--inactive";

export default <template>
  <span class="status-label pyrite-status --{{@level}} {{variant @level}}">
    <span class="status-label-indicator"></span>
    <span class="status-label-text">
      {{i18n (concat "pyrite_extensions.status." @level)}}
    </span>
  </span>
</template>
