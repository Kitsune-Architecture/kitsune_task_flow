import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';
import 'package:kitsune_task_flow/core/rules/services/services_rules.dart';

/// Interfaz pública de `core/` hacia `interface/` para el dominio de tareas.
class TasksConsumerRule {
  final TasksServiceRule _service;

  /// Constructor: recibe el service rule vía injection.
  const TasksConsumerRule({required TasksServiceRule service})
    : _service = service;

  /// Lista las tareas de un proyecto (puntual).
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(int projectId) =>
      _service.fetchByProject(projectId);

  /// Observa las tareas de un proyecto (continua).
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId) =>
      _service.watchByProject(projectId);

  /// Crea una tarea.
  Future<ResponseRule<TasksDataRule>> create(int projectId, String title) =>
      _service.create(projectId, title);

  /// Marca/desmarca completada.
  Future<ResponseRule<Unit>> setDone(int id, {required bool done}) =>
      _service.setDone(id, done: done);

  /// Elimina una tarea.
  Future<ResponseRule<Unit>> delete(int id) => _service.delete(id);
}
