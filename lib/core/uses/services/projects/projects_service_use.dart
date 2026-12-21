import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Implementación concreta de `ProjectsServiceRule`.
///
/// Orquesta infra, origin y adapter, consulta su policy y es la frontera de
/// error (§5.3): captura las excepciones, las registra y las traduce a fallos
/// tipados. Nunca deja escapar una excepción hacia `interface/`.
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
        // La regla la decide la policy; el service decide qué respuesta sale.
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
  /// Elimina el proyecto **y sus tareas** en una sola transacción.
  ///
  /// Es el caso atómico entre dominios (§5.9): si se borrara el proyecto y no
  /// sus tareas, quedarían tareas de nadie. Lo resuelve este service, que posee
  /// la operación, con la transacción de `infra/`, y está declarado en la lista
  /// `atomic` de `kitsune.json`.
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
  /// La frontera de error, en un solo sitio (§5.3): lo capturado se registra y
  /// **no viaja** en el fallo.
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
