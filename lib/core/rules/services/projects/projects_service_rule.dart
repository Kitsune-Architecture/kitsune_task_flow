import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// Contract of the service of projects. Pure abstract class: no logic and no
/// state. Every operation returns `ResponseRule<T>`.
abstract class ProjectsServiceRule {
  /// Lists every project.
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll();

  /// Gets a project by id. Produces a `not_found_` failure if it does not
  /// exist.
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id);

  /// Creates a project with the given name.
  Future<ResponseRule<ProjectsDataRule>> create(String name);

  /// Deletes a project by id. **It requires its backup** (R48). It returns no
  /// data: it uses `Unit`.
  Future<ResponseRule<Unit>> delete(int id, GuardedBackupsDataRule backup);
}
