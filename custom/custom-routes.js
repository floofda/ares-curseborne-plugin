export default function setupCustomRoutes(router) {
  // Define your own custom routes here, just as you would in router.js but using 'router' instead of 'this'.
  // For example:
  // router.route('yourroute');
  router.route('curseborne-census');
  router.route('curseborne-settings');
  router.route('curseborne-play'),
    router.route('scene-focus', { path: '/scene-focus/:id' });
}
