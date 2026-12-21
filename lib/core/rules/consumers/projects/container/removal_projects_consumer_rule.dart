import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// **El fallo detiene.** Borrar un proyecto exige su copia: sin ella no se
/// borra. Si lo que falla es el borrado, la copia **se queda hecha**.
class RemovalProjectsConsumerRule {
  /// Constructor.
  const RemovalProjectsConsumerRule({
    required ProjectsServiceRule projects,
    required BackupsServiceRule backups,
  }) : _projects = projects,
       _backups = backups;

  final ProjectsServiceRule _projects;
  final BackupsServiceRule _backups;

  /// Copia el proyecto y lo borra. **Antes comprueba que está**: lo que un paso
  /// ya hizo se queda, así que lo que puede fallar sin dejar nada va primero.
  Future<ResponseRule<Unit>> delete(int id) async =>
      (await _projects.fetchById(id)).andThen(
        (_) async => (await _backups.guard(
          id,
        )).andThen((backup) => _projects.delete(id, backup)),
      );
}
