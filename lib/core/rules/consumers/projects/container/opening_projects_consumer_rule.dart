import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **El fallo no detiene, y no se dice.** Quitar las copias que sobran va antes
/// de abrir, y que falle no impide abrir: su service ya lo registró.
class OpeningProjectsConsumerRule {
  /// Constructor.
  const OpeningProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Abre el proyecto.
  Future<ResponseRule<ProjectsDataRule>> open(int id) async {
    await _backups.prune();
    return _projects.fetchById(id);
  }
}
