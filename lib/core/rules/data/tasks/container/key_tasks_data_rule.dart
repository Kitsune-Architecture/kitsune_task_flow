import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// **Por qué falló una operación del dominio de tareas** (§5.3).
///
/// Es la clave de un fallo cuando lo único que cambia es la frase. **No es una
/// frase**: lo que se le dice a la persona lo decide la interfaz.
enum KeyTasksDataRule implements KeyFailuresResponseRule {
  /// No existe una tarea con ese id.
  notFound,

  /// El título está vacío después de quitarle los espacios.
  titleEmpty,

  /// El título supera el largo máximo.
  titleTooLong,
}
