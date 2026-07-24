import 'package:kitsune_task_flow/core/infra/infra_core.dart';

/// Dato crudo de una tarea tal como regresa de `infra/` (fila Drift `Task`).
class TasksOriginUse {
  /// Id.
  final int id;

  /// Id del proyecto.
  final int projectId;

  /// Título.
  final String title;

  /// Completada.
  final bool done;

  /// Fecha de creación.
  final DateTime createdAt;

  /// Constructor.
  const TasksOriginUse({
    required this.id,
    required this.projectId,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  /// Arma el origin a partir de la fila cruda.
  factory TasksOriginUse.fromRow(Task row) => TasksOriginUse(
    id: row.id,
    projectId: row.projectId,
    title: row.title,
    done: row.done,
    createdAt: row.createdAt,
  );
}
