import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/app/router/home/home_router.dart' show homeRouter;
import 'package:kitsune_task_flow/interface/app/router/pages/pages_router.dart' show pagesRouter;

/// Router de la aplicación: combina las rutas del layout `home` con las de las
/// páginas independientes.
final GoRouter appRouter = GoRouter(
  initialLocation: '/projects',
  routes: [...homeRouter, ...pagesRouter],
);
