import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:kitsune_task_flow/core/core.dart';

/// Inyección del dominio de tareas (composition root).
final tasksInjectionProvider = Provider<TasksConsumerRule>((ref) {
  return TasksConsumerRule(service: TasksServiceUse());
});

/// Terminar todas las tareas de un proyecto, con su copia.
final finishingTasksInjectionProvider = Provider<FinishingTasksConsumerRule>((
  ref,
) {
  return FinishingTasksConsumerRule(
    tasks: TasksServiceUse(),
    backups: BackupsServiceUse(),
  );
});
