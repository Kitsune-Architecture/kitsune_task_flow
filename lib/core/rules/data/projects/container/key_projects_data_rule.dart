import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// **Por qué falló una operación del dominio de proyectos** (§5.3).
///
/// Es la clave de un fallo cuando lo único que cambia es la frase: la interfaz
/// la resuelve con un `switch` exhaustivo, así que un código nuevo sin su frase
/// no compila. **No es una frase**: lo que se le dice a la persona lo decide la
/// interfaz.
enum KeyProjectsDataRule implements KeyFailuresResponseRule {
  /// No existe un proyecto con ese id.
  notFound,

  /// El nombre está vacío después de quitarle los espacios.
  nameEmpty,

  /// El nombre supera el largo máximo.
  nameTooLong,

  /// Ya existe un proyecto con ese nombre.
  nameTaken,

  /// La copia de seguridad es de otro proyecto.
  wrongBackup,
}
