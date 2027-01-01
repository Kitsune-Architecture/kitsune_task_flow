/// Clean domain model of a project (Data Rule).
///
/// Domain `projects` of the structure `data/`. It lives in `container/` next to
/// the codes of its failures. Private constructor, semantic factory and
/// `copyWith`. No business logic, no access to `infra/`, no frameworks.
class ProjectsDataRule {
  /// Identifier.
  final int id;

  /// Name of the project.
  final String name;

  /// Creation date.
  final DateTime createdAt;

  const ProjectsDataRule._({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// Builds a `ProjectsDataRule` from its parts, already transformed.
  factory ProjectsDataRule.fromParts({
    required int id,
    required String name,
    required DateTime createdAt,
  }) => ProjectsDataRule._(id: id, name: name, createdAt: createdAt);

  /// Copy with changes.
  ProjectsDataRule copyWith({int? id, String? name, DateTime? createdAt}) =>
      ProjectsDataRule._(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
      );
}
