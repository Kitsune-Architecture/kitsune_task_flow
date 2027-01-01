/// A backup that has been kept.
class BackupsDataRule {
  const BackupsDataRule._({
    required this.id,
    required this.projectId,
    required this.file,
  });

  /// From its parts.
  factory BackupsDataRule.fromParts({
    required int id,
    required int projectId,
    required String file,
  }) => BackupsDataRule._(id: id, projectId: projectId, file: file);

  /// Identifier.
  final int id;

  /// Project backed up.
  final int projectId;

  /// Its file.
  final String file;
}
