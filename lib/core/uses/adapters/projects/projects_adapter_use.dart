import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// The only point of transformation between the raw data (origin) and the
/// domain model (data rule). No state, no access to `infra/`, no business
/// decisions. It is the firewall that produces the agnostic data rule.
class ProjectsAdapterUse {
  const ProjectsAdapterUse._();

  /// Reading: transforms the origin into the clean data rule.
  static ProjectsDataRule toDataRule(ProjectsOriginUse origin) =>
      ProjectsDataRule.fromParts(
        id: origin.id,
        name: origin.name,
        createdAt: origin.createdAt,
      );
}
