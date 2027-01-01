import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Public interface of `core/` towards `interface/` for the domain of projects.
///
/// It receives its `ProjectsServiceRule` by injection (it never instantiates
/// it) and delegates to it. It is the stable boundary between `interface/` and
/// `core/`.
class ProjectsConsumerRule {
  final ProjectsServiceRule _service;

  /// Constructor: receives the service rule through an injection.
  const ProjectsConsumerRule({required ProjectsServiceRule service})
    : _service = service;

  /// Lists every project.
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll() =>
      _service.fetchAll();

  /// Creates a project.
  Future<ResponseRule<ProjectsDataRule>> create(String name) =>
      _service.create(name);
}
