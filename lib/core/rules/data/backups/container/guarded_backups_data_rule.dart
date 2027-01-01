/// **Proof** (R48): the project [projectId] has its backup made. Only the
/// domain of the backups builds it.
class GuardedBackupsDataRule {
  const GuardedBackupsDataRule._({required this.projectId});

  /// The service of the backups issues it.
  factory GuardedBackupsDataRule.fromParts({required int projectId}) =>
      GuardedBackupsDataRule._(projectId: projectId);

  /// Project backed up.
  final int projectId;
}
