import 'package:kitsune_task_flow/core/infra/infra_core.dart';

/// Raw data of a task as it comes back from `infra/` (Drift row `Task`).
class TasksOriginUse {
  /// Id.
  final int id;

  /// Id of the project.
  final int projectId;

  /// Title.
  final String title;

  /// Completed.
  final bool done;

  /// Creation date.
  final DateTime createdAt;

  /// Constructor.
  const TasksOriginUse({
    required this.id,
    required this.projectId,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  /// Builds the origin from the raw row.
  factory TasksOriginUse.fromRow(Task row) => TasksOriginUse(
    id: row.id,
    projectId: row.projectId,
    title: row.title,
    done: row.done,
    createdAt: row.createdAt,
  );
}
