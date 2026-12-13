export default {
  resource: "admin.adminPlugins.show",
  path: "/plugins",
  map() {
    this.route("pyrite-registry", { path: "registry" }, function () {
      // Scoped ids keep their slash: /registry/@scope/name.
      this.route("show", { path: "/*ext_id" });
    });
  },
};
