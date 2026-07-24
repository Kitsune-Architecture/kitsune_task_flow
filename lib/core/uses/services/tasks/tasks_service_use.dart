import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';
import 'package:kitsune_task_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Implementación concreta de `TasksServiceRule`. Frontera de error: captura
/// excepciones y las traduce a fallos tipados.
class TasksServiceUse implements TasksServiceRule {
  final AppDatabaseInfra _db = AppDatabaseInfra.instance;

  @override
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(int projectId) async {
    try {
      final rows = await _db.tasksByProject(projectId);
      final data = rows
          .map((r) => TasksAdapterUse.toDataRule(TasksOriginUse.fromRow(r)))
          .toList();
      return SuccessResponseRule(data: data);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId) async* {
    try {
      await for (final rows in _db.watchTasksByProject(projectId)) {
        final data = rows
            .map((r) => TasksAdapterUse.toDataRule(TasksOriginUse.fromRow(r)))
            .toList();
        yield SuccessResponseRule(data: data);
      }
    } on Object catch (e) {
      yield FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Future<ResponseRule<TasksDataRule>> create(int projectId, String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      return const FailureResponseRule(
        failure: ValidationFailuresResponseRule('El título no puede estar vacío'),
      );
    }
    try {
      final row = await _db.insertTask(projectId: projectId, title: trimmed);
      final data = TasksAdapterUse.toDataRule(TasksOriginUse.fromRow(row));
      return SuccessResponseRule(data: data);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Future<ResponseRule<Unit>> setDone(int id, {required bool done}) async {
    try {
      final affected = await _db.setTaskDone(id, done: done);
      if (affected == 0) {
        return const FailureResponseRule(
          failure: NotFoundFailuresResponseRule('Tarea no encontrada'),
        );
      }
      return const SuccessResponseRule(data: unit);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }

  @override
  Future<ResponseRule<Unit>> delete(int id) async {
    try {
      final affected = await _db.deleteTask(id);
      if (affected == 0) {
        return const FailureResponseRule(
          failure: NotFoundFailuresResponseRule('Tarea no encontrada'),
        );
      }
      return const SuccessResponseRule(data: unit);
    } on Object catch (e) {
      return FailureResponseRule(
        failure: InfrastructureFailuresResponseRule(e.toString()),
      );
    }
  }
}
