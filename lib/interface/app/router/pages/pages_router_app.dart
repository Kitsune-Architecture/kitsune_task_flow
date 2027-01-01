import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/pages/pages_interface.dart';

part 'pages_router_app.g.dart';

/// Routes of the standalone pages (outside any layout).
List<RouteBase> get pagesRouter => $appRoutes;

/// Detail of a project: standalone page, full screen.
@TypedGoRoute<ProjectDetailRoute>(
  path: ProjectDetailPage.path,
  name: ProjectDetailPage.name,
)
class ProjectDetailRoute extends GoRouteData with $ProjectDetailRoute {
  /// Constructor.
  const ProjectDetailRoute({required this.projectId});

  /// Id of the project to show.
  final int projectId;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ProjectDetailPage(projectId: projectId);
}
