import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// Las reglas de negocio puras del dominio de proyectos (R41).
///
/// Sin estado, sin `infra/` y sin la respuesta universal: recibe valores
/// simples y devuelve valores simples y data rules de su dominio. Solo la
/// consulta el service use (R42), que decide qué respuesta sale de lo que la
/// policy calculó.
abstract final class ProjectsPolicyRule {
  /// Largo máximo del nombre de un proyecto.
  ///
  /// La tabla también lo limita, pero allí un nombre largo sería un fallo de
  /// infraestructura. Decidirlo aquí lo convierte en una validación con su
  /// propia clave.
  static const int nameMaxLength = 120;

  /// El nombre tal como se guarda: sin espacios alrededor.
  static String normalizedName(String name) => name.trim();

  /// Por qué un nombre ya normalizado no se puede usar, o `null` si se puede.
  ///
  /// Devuelve **la clave**, nunca una frase: lo que se le dice a la persona lo
  /// decide la interfaz (§5.3).
  static KeyProjectsDataRule? nameProblem(String name) {
    if (name.isEmpty) {
      return KeyProjectsDataRule.nameEmpty;
    }
    if (name.length > nameMaxLength) {
      return KeyProjectsDataRule.nameTooLong;
    }
    return null;
  }

  /// Si la copia es la de este proyecto.
  static bool isBackupOf(int id, {required int copied}) => copied == id;
}
