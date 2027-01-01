import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Public interface of `core/` towards `interface/` for the domain of tasks.
class TasksConsumerRule {
  final TasksServiceRule _service;

  /// Constructor: receives the service rule through an injection.
  const TasksConsumerRule({required TasksServiceRule service})
    : _service = service;

  /// Lists the tasks of a project (one-off).
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(int projectId) =>
      _service.fetchByProject(projectId);

  /// Watches the tasks of a project (continuous).
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId) =>
      _service.watchByProject(projectId);

  /// Creates a task.
  Future<ResponseRule<TasksDataRule>> create(int projectId, String title) =>
      _service.create(projectId, title);

  /// Marks or unmarks it as completed.
  Future<ResponseRule<Unit>> setDone(int id, {required bool done}) =>
      _service.setDone(id, done: done);

  /// Deletes a task.
  Future<ResponseRule<Unit>> delete(int id) => _service.delete(id);
}
