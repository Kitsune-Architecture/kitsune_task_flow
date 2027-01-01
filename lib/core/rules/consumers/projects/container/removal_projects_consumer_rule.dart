import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **The failure stops it.** Deleting a project requires its backup: without
/// it, it is not deleted. If what fails is the deletion, the backup **stays
/// made**.
class RemovalProjectsConsumerRule {
  /// Constructor.
  const RemovalProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Backs up the project and deletes it. **It first checks that it is there**:
  /// what a step has already done stays done, so what can fail without leaving
  /// anything behind goes first.
  Future<ResponseRule<Unit>> delete(int id) async =>
      (await _projects.fetchById(id)).andThen(
        (_) async => (await _backups.guard(
          id,
        )).andThen((backup) => _projects.delete(id, backup)),
      );
}
