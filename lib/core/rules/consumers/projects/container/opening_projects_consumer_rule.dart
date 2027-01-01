import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **The failure does not stop it, and is not told.** Removing the backups that
/// are left over goes before opening, and its failing does not prevent opening:
/// its service already logged it.
class OpeningProjectsConsumerRule {
  /// Constructor.
  const OpeningProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Opens the project.
  Future<ResponseRule<ProjectsDataRule>> open(int id) async {
    await _backups.prune();
    return _projects.fetchById(id);
  }
}
