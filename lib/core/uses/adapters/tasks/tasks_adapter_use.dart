import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Transforma un `TasksOriginUse` (crudo) en un `TasksDataRule` (agnóstico).
class TasksAdapterUse {
  const TasksAdapterUse._();

  /// Lectura: origin -> data rule.
  static TasksDataRule toDataRule(TasksOriginUse origin) =>
      TasksDataRule.fromParts(
        id: origin.id,
        projectId: origin.projectId,
        title: origin.title,
        done: origin.done,
        createdAt: origin.createdAt,
      );
}
