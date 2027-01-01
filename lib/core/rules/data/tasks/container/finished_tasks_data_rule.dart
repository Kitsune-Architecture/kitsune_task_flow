/// **The tasks finished all at once, and whether their backup was made.** The
/// backup can fail without undoing the rest, and this data says so (§5.8.2).
class FinishedTasksDataRule {
  const FinishedTasksDataRule._({required this.count, required this.hasBackup});

  /// From its parts.
  factory FinishedTasksDataRule.fromParts({
    required int count,
    required bool hasBackup,
  }) => FinishedTasksDataRule._(count: count, hasBackup: hasBackup);

  /// How many were pending and were finished.
  final int count;

  /// Whether the backup was kept.
  final bool hasBackup;
}
