import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Interfaz pública de `core/` hacia `interface/` para el dominio de proyectos.
///
/// Recibe su `ProjectsServiceRule` por inyección (nunca lo instancia) y delega
/// en él. Es la frontera estable entre `interface/` y `core/`.
class ProjectsConsumerRule {
  final ProjectsServiceRule _service;

  /// Constructor: recibe el service rule vía injection.
  const ProjectsConsumerRule({required ProjectsServiceRule service})
    : _service = service;

  /// Lista todos los proyectos.
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll() =>
      _service.fetchAll();

  /// Obtiene un proyecto por id.
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id) =>
      _service.fetchById(id);

  /// Crea un proyecto.
  Future<ResponseRule<ProjectsDataRule>> create(String name) =>
      _service.create(name);

  /// Elimina un proyecto.
  Future<ResponseRule<Unit>> delete(int id) => _service.delete(id);
}
