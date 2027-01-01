import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/app/router/home/home_router_app.dart'
    show homeRouter;
import 'package:kitsune_task_flow/interface/app/router/pages/pages_router_app.dart'
    show pagesRouter;
import 'package:kitsune_task_flow/interface/layouts/layouts_interface.dart';

/// Router of the application: combines the routes of the `home` layout with the
/// ones of the standalone pages. The routes are declared typed, but the screens
/// navigate them **by name**, so as not to import `app/router/`.
final GoRouter appRouter = GoRouter(
  initialLocation: ProjectsPageHome.path,
  routes: [...homeRouter, ...pagesRouter],
);
