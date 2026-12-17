import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/app/router/home/home_router_app.dart'
    show homeRouter;
import 'package:kitsune_task_flow/interface/app/router/pages/pages_router_app.dart'
    show pagesRouter;
import 'package:kitsune_task_flow/interface/layouts/layouts_interface.dart';

/// Router de la aplicación: combina las rutas del layout `home` con las de las
/// páginas independientes. Las rutas se declaran tipadas, pero las pantallas
/// las navegan **por nombre**, para no importar `app/router/`.
final GoRouter appRouter = GoRouter(
  initialLocation: ProjectsPageHome.path,
  routes: [...homeRouter, ...pagesRouter],
);
