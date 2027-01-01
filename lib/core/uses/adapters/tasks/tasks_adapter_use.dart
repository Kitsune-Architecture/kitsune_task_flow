import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// Transforms a `TasksOriginUse` (raw) into a `TasksDataRule` (agnostic).
class TasksAdapterUse {
  const TasksAdapterUse._();

  /// Reading: origin -> data rule.
  static TasksDataRule toDataRule(TasksOriginUse origin) =>
      TasksDataRule.fromParts(
        id: origin.id,
        projectId: origin.projectId,
        title: origin.title,
        done: origin.done,
        createdAt: origin.createdAt,
      );
}
