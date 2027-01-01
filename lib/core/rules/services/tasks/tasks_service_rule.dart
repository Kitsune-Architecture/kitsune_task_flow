import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// Contract of the service of tasks. Every operation is bounded to a project by
/// its identifier.
abstract class TasksServiceRule {
  /// Lists the tasks of a project (one-off operation).
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(int projectId);

  /// Watches the tasks of a project (continuous operation): gives a stream of
  /// universal responses that emits again on every change.
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId);

  /// Creates a task in a project.
  Future<ResponseRule<TasksDataRule>> create(int projectId, String title);

  /// Marks or unmarks a task as completed. It returns no data: it uses `Unit`.
  Future<ResponseRule<Unit>> setDone(int id, {required bool done});

  /// Finishes all the pending ones of a project, and says how many there were.
  Future<ResponseRule<int>> finishAll(int projectId);

  /// Deletes a task. It returns no data: it uses `Unit`.
  Future<ResponseRule<Unit>> delete(int id);
}
