import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Finishes every task of a project, and keeps a backup afterwards.
///
/// **If the backup fails, it does not stop, and it is told** (§5.8.2): the
/// tasks are already finished and are not undone because of it, but the person
/// counts on the backup.
class FinishingTasksConsumerRule {
  /// Constructor: the services of the two domains, through an injection.
  const FinishingTasksConsumerRule({
    required TasksServiceRule tasks,
    required BackupsServiceRule backups,
  }) : _tasks = tasks,
       _backups = backups;

  final TasksServiceRule _tasks;
  final BackupsServiceRule _backups;

  /// Finishes the pending tasks, and says whether the backup was made.
  Future<ResponseRule<FinishedTasksDataRule>> finish(int projectId) async {
    final finished = await _tasks.finishAll(projectId);
    return finished.andThen((_) async {
      final backup = await _backups.guard(projectId);
      return finished.map(
        (count) => FinishedTasksDataRule.fromParts(
          count: count,
          hasBackup: backup.resolve(
            onSuccess: (_, _) => true,
            onFailure: (_) => false,
          ),
        ),
      );
    });
  }
}
