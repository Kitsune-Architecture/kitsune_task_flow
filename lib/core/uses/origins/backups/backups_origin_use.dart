import 'package:kitsune_task_flow/core/infra/infra_core.dart';

/// The row of a backup, untransformed.
class BackupsOriginUse {
  /// Constructor.
  const BackupsOriginUse({
    required this.id,
    required this.projectId,
    required this.file,
  });

  /// From the row.
  factory BackupsOriginUse.fromRow(Backup row) =>
      BackupsOriginUse(id: row.id, projectId: row.projectId, file: row.file);

  /// Identifier.
  final int id;

  /// Project backed up.
  final int projectId;

  /// File.
  final String file;
}
