import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/pages/pages_interface.dart';

part 'pages_router_app.g.dart';

/// Rutas de las páginas independientes (fuera de cualquier layout).
List<RouteBase> get pagesRouter => $appRoutes;

/// Detalle de un proyecto: página independiente, pantalla completa.
@TypedGoRoute<ProjectDetailRoute>(
  path: ProjectDetailPage.path,
  name: ProjectDetailPage.name,
)
class ProjectDetailRoute extends GoRouteData with $ProjectDetailRoute {
  /// Constructor.
  const ProjectDetailRoute({required this.projectId});

  /// Id del proyecto a mostrar.
  final int projectId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProjectDetailPage(projectId: projectId);
}
