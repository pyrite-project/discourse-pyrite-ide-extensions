import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";

export default class PyriteRegistryShowRoute extends DiscourseRoute {
  async model({ ext_id }) {
    const result = await ajax(
      `/pyrite/registry/admin/extensions/${ext_id}.json`
    );
    return result.extension;
  }

  titleToken() {
    return this.currentModel?.name;
  }
}
