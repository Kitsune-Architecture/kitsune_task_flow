import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// From the origin to the data rule.
class BackupsAdapterUse {
  const BackupsAdapterUse._();

  /// Reading.
  static BackupsDataRule toDataRule(BackupsOriginUse origin) =>
      BackupsDataRule.fromParts(
        id: origin.id,
        projectId: origin.projectId,
        file: origin.file,
      );
}
