// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pages_router_app.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$projectDetailRoute];

RouteBase get $projectDetailRoute => GoRouteData.$route(
  path: '/project/:projectId',
  name: 'project_detail',
  hasOverriddenOnExit: false,
  factory: $ProjectDetailRoute._fromState,
);

mixin $ProjectDetailRoute on GoRouteData {
  static ProjectDetailRoute _fromState(GoRouterState state) =>
      ProjectDetailRoute(
        projectId: int.parse(state.pathParameters['projectId']!),
      );

  ProjectDetailRoute get _self => this as ProjectDetailRoute;

  @override
  String get location => GoRouteData.$location(
    '/project/${Uri.encodeComponent(_self.projectId.toString())}',
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
