import 'package:kitsune_task_flow/core/rules/data/tasks/tasks_data_rules.dart';

/// Las reglas de negocio puras del dominio de tareas (R41).
///
/// Solo la consulta el service use (R42).
abstract final class TasksPolicyRule {
  /// Largo máximo del título de una tarea.
  static const int titleMaxLength = 200;

  /// El título tal como se guarda: sin espacios alrededor.
  static String normalizedTitle(String title) => title.trim();

  /// Por qué un título ya normalizado no se puede usar, o `null` si se puede.
  static KeyTasksDataRule? titleProblem(String title) {
    if (title.isEmpty) {
      return KeyTasksDataRule.titleEmpty;
    }
    if (title.length > titleMaxLength) {
      return KeyTasksDataRule.titleTooLong;
    }
    return null;
  }
}
