/// Clean domain model of a task (Data Rule).
///
/// It references its project by identifier (`projectId`): it never embeds the
/// `ProjectsDataRule`. It is the rule of isolation between domains (§5.10).
class TasksDataRule {
  /// Identifier of the task.
  final int id;

  /// Identifier of the project it belongs to (reference by id).
  final int projectId;

  /// Title of the task.
  final String title;

  /// Whether it is completed.
  final bool done;

  /// Creation date.
  final DateTime createdAt;

  const TasksDataRule._({
    required this.id,
    required this.projectId,
    required this.title,
    required this.done,
    required this.createdAt,
  });

  /// Builds a `TasksDataRule` from its parts.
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

  /// Copy with changes.
  TasksDataRule copyWith({bool? done}) => TasksDataRule._(
    id: id,
    projectId: projectId,
    title: title,
    done: done ?? this.done,
    createdAt: createdAt,
  );
}
