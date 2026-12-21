import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// Contrato del servicio de proyectos. Clase abstracta pura: sin lógica ni
/// estado. Toda operación retorna `ResponseRule<T>`.
abstract class ProjectsServiceRule {
  /// Lista todos los proyectos.
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll();

  /// Obtiene un proyecto por id. Produce un fallo `not_found_` si no existe.
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id);

  /// Crea un proyecto con el nombre dado.
  Future<ResponseRule<ProjectsDataRule>> create(String name);

  /// Elimina un proyecto por id. **Exige su copia de seguridad** (R48).
  /// No retorna dato: usa `Unit`.
  Future<ResponseRule<Unit>> delete(int id, GuardedBackupsDataRule backup);
}
