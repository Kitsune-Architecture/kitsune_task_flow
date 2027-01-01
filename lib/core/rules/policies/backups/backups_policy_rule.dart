import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// The pure rules of the backups.
abstract final class BackupsPolicyRule {
  /// How many are kept.
  static const int kept = 3;

  /// The ones left over, out of [all], sorted from oldest to newest.
  static List<BackupsDataRule> expired(List<BackupsDataRule> all) =>
      all.length <= kept ? const [] : all.sublist(0, all.length - kept);
}
