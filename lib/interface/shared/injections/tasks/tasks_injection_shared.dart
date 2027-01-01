import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Injection of the domain of tasks (composition root).
final tasksInjectionProvider = Provider<TasksConsumerRule>((ref) {
  return TasksConsumerRule(service: TasksServiceUse());
});

/// Finishing every task of a project, with its backup.
final finishingTasksInjectionProvider = Provider<FinishingTasksConsumerRule>((
  ref,
) {
  return FinishingTasksConsumerRule(
    tasks: TasksServiceUse(),
    backups: BackupsServiceUse(),
  );
});
