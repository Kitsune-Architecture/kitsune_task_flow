import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kitsune_task_flow/interface/layouts/layouts_interface.dart';

part 'home_router_app.g.dart';

/// Routes of the `home` layout: the shell and its child pages.
List<RouteBase> get homeRouter => $appRoutes;

/// Shell of the `home` layout: wraps its pages with the navigation of the
/// layout.
@TypedShellRoute<HomeShellRouteData>(
  routes: <TypedGoRoute<GoRouteData>>[
    TypedGoRoute<ProjectsRoute>(
      path: ProjectsPageHome.path,
      name: ProjectsPageHome.name,
    ),
    TypedGoRoute<AboutRoute>(
      path: AboutPageHome.path,
      name: AboutPageHome.name,
    ),
  ],
)
class HomeShellRouteData extends ShellRouteData {
  /// Constructor.
  const HomeShellRouteData();

  @override
  Widget builder(BuildContext context, GoRouterState state, Widget navigator) =>
      HomeLayout(child: navigator);
}

/// Projects tab.
class ProjectsRoute extends GoRouteData with $ProjectsRoute {
  /// Constructor.
  const ProjectsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProjectsPageHome();
}

/// "About" tab.
class AboutRoute extends GoRouteData with $AboutRoute {
  /// Constructor.
  const AboutRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const AboutPageHome();
}
