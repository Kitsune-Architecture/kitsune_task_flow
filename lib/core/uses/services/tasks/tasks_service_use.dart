import 'dart:async';

import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Implementación concreta de `TasksServiceRule`.
///
/// Consulta su policy y es la frontera de error (§5.3): captura las
/// excepciones, las registra y las traduce a fallos tipados.
class TasksServiceUse implements TasksServiceRule {
  final AppDatabaseInfra _database = AppDatabaseInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  @override
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(int projectId) =>
      _boundary(() async {
        final rows = await _database.tasksByProject(projectId);
        return SuccessResponseRule(data: rows.map(_toDataRule).toList());
      });

  // #region watch
  /// Operación continua (§5.6): cada emisión es un `ResponseRule<T>`, y un
  /// error también llega como una emisión, nunca como una excepción: se
  /// registra, se emite el fallo y el stream termina.
  ///
  /// **Transforma el stream de `infra/`, y no es un `async*`**: cancelar un
  /// `async*` que espera dentro de un `await for` no termina hasta su siguiente
  /// `yield`, y la consulta de la base seguiría abierta hasta el próximo
  /// cambio (R36). Así, cancelar llega a `infra/` en el acto.
  @override
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId) =>
      _database
          .watchTasksByProject(projectId)
          .map<ResponseRule<List<TasksDataRule>>>(
            (rows) => SuccessResponseRule(data: rows.map(_toDataRule).toList()),
          )
          .transform(
            StreamTransformer.fromHandlers(
              handleError: (error, stack, sink) {
                _log.error('tasks', error, stack);
                sink
                  ..add(
                    const FailureResponseRule(
                      failure: InfrastructureFailuresResponseRule(),
                    ),
                  )
                  ..close();
              },
            ),
          );
  // #endregion watch

  @override
  Future<ResponseRule<TasksDataRule>> create(int projectId, String title) =>
      _boundary(() async {
        final normalized = TasksPolicyRule.normalizedTitle(title);
        final invalid = switch (TasksPolicyRule.titleProblem(normalized)) {
          null => null,
          KeyTasksDataRule.titleTooLong =>
            const TooLongValidationFailuresResponseRule(
              KeyTasksDataRule.titleTooLong,
              limit: TasksPolicyRule.titleMaxLength,
            ),
          final problem => ValidationFailuresResponseRule.keyed(problem),
        };
        if (invalid != null) {
          return FailureResponseRule(failure: invalid);
        }
        final row = await _database.insertTask(
          projectId: projectId,
          title: normalized,
        );
        return SuccessResponseRule(data: _toDataRule(row));
      });

  @override
  Future<ResponseRule<Unit>> setDone(int id, {required bool done}) => _boundary(
    () async {
      final affected = await _database.setTaskDone(id, done: done);
      return affected == 0 ? _notFound : const SuccessResponseRule(data: unit);
    },
  );

  @override
  Future<ResponseRule<int>> finishAll(int projectId) => _boundary(
    () async =>
        SuccessResponseRule(data: await _database.finishTasks(projectId)),
  );

  @override
  Future<ResponseRule<Unit>> delete(int id) => _boundary(() async {
    final affected = await _database.deleteTask(id);
    return affected == 0 ? _notFound : const SuccessResponseRule(data: unit);
  });

  static const ResponseRule<Unit> _notFound = FailureResponseRule(
    failure: NotFoundFailuresResponseRule.keyed(KeyTasksDataRule.notFound),
  );

  /// La frontera de error, en un solo sitio (§5.3).
  Future<ResponseRule<T>> _boundary<T>(
    Future<ResponseRule<T>> Function() operation,
  ) async {
    try {
      return await operation();
    } on Object catch (error, stack) {
      _log.error('tasks', error, stack);
      return FailureResponseRule(
        failure: const InfrastructureFailuresResponseRule(),
      );
    }
  }

  TasksDataRule _toDataRule(Task row) =>
      TasksAdapterUse.toDataRule(TasksOriginUse.fromRow(row));
}
