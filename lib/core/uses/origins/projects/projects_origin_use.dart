import 'package:kitsune_task_flow/core/infra/infra_core.dart';

/// Raw data of a project as it comes back from `infra/` (Drift row `Project`),
/// untransformed. The origin may know the format of its source; the agnosticism
/// is guaranteed from the adapter upwards.
class ProjectsOriginUse {
  /// Identifier.
  final int id;

  /// Name.
  final String name;

  /// Creation date (as the source gives it).
  final DateTime createdAt;

  /// Constructor.
  const ProjectsOriginUse({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  /// Builds the origin from the raw row of the database.
  factory ProjectsOriginUse.fromRow(Project row) =>
      ProjectsOriginUse(id: row.id, name: row.name, createdAt: row.createdAt);
}
