/// Modelo de dominio limpio de una tarea (Data Rule).
///
/// Referencia a su proyecto por identificador (`projectId`): nunca embebe el
/// `ProjectsDataRule`. Es la regla de aislamiento entre dominios (cap. 5.10).
class TasksDataRule {
  /// Identificador de la tarea.
  final int id;

  /// Identificador del proyecto al que pertenece (referencia por id).
  final int projectId;

  /// Título de la tarea.
  final String title;

  /// Si está completada.
  final bool done;

  /// Fecha de creación.
  final DateTime createdAt;

  const TasksDataRule._({
    required this.id,
    required this.projectId,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  /// Construye un `TasksDataRule` a partir de sus partes.
  factory TasksDataRule.fromParts({
    required int id,
    required int projectId,
    required String title,
    required bool done,
    required DateTime createdAt,
  }) => TasksDataRule._(
    id: id,
    projectId: projectId,
    title: title,
    done: done,
    createdAt: createdAt,
  );

  /// Copia con cambios.
  TasksDataRule copyWith({bool? done}) => TasksDataRule._(
    id: id,
    projectId: projectId,
    title: title,
    done: done ?? this.done,
    createdAt: createdAt,
  );
}
