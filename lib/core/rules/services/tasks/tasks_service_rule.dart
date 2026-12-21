import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// Contrato del servicio de tareas. Todas las operaciones se acotan a un
/// proyecto por su identificador.
abstract class TasksServiceRule {
  /// Lista las tareas de un proyecto (operación puntual).
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(int projectId);

  /// Observa las tareas de un proyecto (operación continua): entrega un flujo
  /// de respuestas universales que se re-emite ante cada cambio.
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(int projectId);

  /// Crea una tarea en un proyecto.
  Future<ResponseRule<TasksDataRule>> create(int projectId, String title);

  /// Marca o desmarca una tarea como completada. No retorna dato: usa `Unit`.
  Future<ResponseRule<Unit>> setDone(int id, {required bool done});

  /// Termina todas las pendientes de un proyecto, y dice cuántas eran.
  Future<ResponseRule<int>> finishAll(int projectId);

  /// Elimina una tarea. No retorna dato: usa `Unit`.
  Future<ResponseRule<Unit>> delete(int id);
}
