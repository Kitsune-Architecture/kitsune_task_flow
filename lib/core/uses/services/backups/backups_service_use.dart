import 'package:kitsune_task_flow/core/infra/infra_core.dart';
import 'package:kitsune_task_flow/core/rules/rules_core.dart';
import 'package:kitsune_task_flow/core/uses/adapters/adapters_uses.dart';
import 'package:kitsune_task_flow/core/uses/origins/origins_uses.dart';

/// The backups: a file and its row.
class BackupsServiceUse implements BackupsServiceRule {
  final AppDatabaseInfra _database = AppDatabaseInfra.instance;
  final BackupsFilesInfra _files = BackupsFilesInfra.instance;
  final LogConsoleInfra _log = LogConsoleInfra.instance;

  /// **It crosses two resources, so it compensates** (§5.9): if the row cannot
  /// be kept, it deletes the file it has just written.
  @override
  Future<ResponseRule<GuardedBackupsDataRule>> guard(int projectId) =>
      _boundary(() async {
        final tasks = await _database.tasksByProject(projectId);
        final file = await _files.write(projectId, {
          'project': (await _database.projectById(projectId))?.name,
          'tasks': [for (final task in tasks) task.title],
        });
        try {
          await _database.insertBackup(projectId: projectId, file: file);
        } on Object catch (error, stack) {
          _log.error('backups', error, stack);
          await _files.remove(file);
          return const FailureResponseRule(
            failure: InfrastructureFailuresResponseRule(),
          );
        }
        return SuccessResponseRule(
          data: GuardedBackupsDataRule.fromParts(projectId: projectId),
        );
      });

  @override
  Future<ResponseRule<int>> prune() => _boundary(() async {
    final expired = BackupsPolicyRule.expired(await _all());
    for (final backup in expired) {
      await _files.remove(backup.file);
      await _database.deleteBackup(backup.id);
    }
    return SuccessResponseRule(data: expired.length);
  });

  Future<List<BackupsDataRule>> _all() async => [
    for (final row in await _database.allBackups())
      BackupsAdapterUse.toDataRule(BackupsOriginUse.fromRow(row)),
  ];

  Future<ResponseRule<T>> _boundary<T>(
    Future<ResponseRule<T>> Function() operation,
  ) async {
    try {
      return await operation();
    } on Object catch (error, stack) {
      _log.error('backups', error, stack);
      return FailureResponseRule(
        failure: const InfrastructureFailuresResponseRule(),
      );
    }
  }
}
