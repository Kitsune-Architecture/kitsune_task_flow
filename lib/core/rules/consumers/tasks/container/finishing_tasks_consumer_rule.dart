import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Termina todas las tareas de un proyecto, y guarda después una copia.
///
/// **Si la copia falla, no detiene, y se dice** (§5.8.2): las tareas ya están
/// terminadas y no se deshacen por ella, pero la persona cuenta con la copia.
class FinishingTasksConsumerRule {
  /// Constructor: los services de los dos dominios, vía injection.
  const FinishingTasksConsumerRule({
    required TasksServiceRule tasks,
    required BackupsServiceRule backups,
  }) : _tasks = tasks,
       _backups = backups;

  final TasksServiceRule _tasks;
  final BackupsServiceRule _backups;

  /// Termina las tareas pendientes, y dice si quedó la copia.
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
