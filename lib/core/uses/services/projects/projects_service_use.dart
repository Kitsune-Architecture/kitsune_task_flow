import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Concrete implementation of `ProjectsServiceRule`.
///
/// It orchestrates infra, origin and adapter, consults its policy and is the
/// error boundary (§5.3): it catches the exceptions, logs them and translates
/// them into typed failures. It never lets an exception escape towards
/// `interface/`.
class ProjectsServiceUse implements ProjectsServiceRule {
  final AppDatabaseInfra _database = AppDatabaseInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll() =>
      _boundary(() async {
        final rows = await _database.allProjects();
        return SuccessResponseRule(data: rows.map(_toDataRule).toList());
      });

  @override
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id) =>
      _boundary(() async {
        final row = await _database.projectById(id);
        if (row == null) {
          return const FailureResponseRule(
            failure: NotFoundFailuresResponseRule.keyed(
              KeyProjectsDataRule.notFound,
            ),
          );
        }
        return SuccessResponseRule(data: _toDataRule(row));
      });

  // #region create
  @override
  Future<ResponseRule<ProjectsDataRule>> create(String name) =>
      _boundary(() async {
        // The policy decides the rule; the service decides which response comes
        // out.
        final normalized = ProjectsPolicyRule.normalizedName(name);
        final invalid = switch (ProjectsPolicyRule.nameProblem(normalized)) {
          null => null,
          KeyProjectsDataRule.nameTooLong =>
            const TooLongValidationFailuresResponseRule(
              KeyProjectsDataRule.nameTooLong,
              limit: ProjectsPolicyRule.nameMaxLength,
            ),
          final problem => ValidationFailuresResponseRule.keyed(problem),
        };
        if (invalid != null) {
          return FailureResponseRule(failure: invalid);
        }
        if (await _database.existsByName(normalized)) {
          return const FailureResponseRule(
            failure: ConflictFailuresResponseRule.keyed(
              KeyProjectsDataRule.nameTaken,
            ),
          );
        }
        final row = await _database.insertProject(name: normalized);
        return SuccessResponseRule(data: _toDataRule(row));
      });
  // #endregion create

  // #region delete
  /// Deletes the project **and its tasks** in a single transaction.
  ///
  /// It is the atomic case between domains (§5.9): if the project were deleted
  /// and not its tasks, there would be tasks of nobody. This service, which
  /// owns the operation, solves it with the transaction of `infra/`, and it is
  /// declared in the `atomic` list of `kitsune.json`.
  @override
  Future<ResponseRule<Unit>> delete(int id, GuardedBackupsDataRule backup) =>
      _boundary(() async {
        if (!ProjectsPolicyRule.isBackupOf(id, copied: backup.projectId)) {
          return const FailureResponseRule(
            failure: ConflictFailuresResponseRule.keyed(
              KeyProjectsDataRule.wrongBackup,
            ),
          );
        }
        final affected = await _database.deleteProjectCascade(id);
        if (affected == 0) {
          return const FailureResponseRule(
            failure: NotFoundFailuresResponseRule.keyed(
              KeyProjectsDataRule.notFound,
            ),
          );
        }
        return const SuccessResponseRule(data: unit);
      });
  // #endregion delete

  // #region boundary
  /// The error boundary, in a single place (§5.3): what is caught is logged and
  /// **does not travel** in the failure.
  Future<ResponseRule<T>> _boundary<T>(
    Future<ResponseRule<T>> Function() operation,
  ) async {
    try {
      return await operation();
    } on Object catch (error, stack) {
      _log.error('projects', error, stack);
      return FailureResponseRule(
        failure: const InfrastructureFailuresResponseRule(),
      );
    }
  }
  // #endregion boundary

  ProjectsDataRule _toDataRule(Project row) =>
      ProjectsAdapterUse.toDataRule(ProjectsOriginUse.fromRow(row));
}
