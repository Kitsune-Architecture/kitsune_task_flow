import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// Contract of the backups.
abstract class BackupsServiceRule {
  /// Makes the backup of a project and gives its proof.
  Future<ResponseRule<GuardedBackupsDataRule>> guard(int projectId);

  /// Removes the ones left over. Says how many.
  Future<ResponseRule<int>> prune();
}
