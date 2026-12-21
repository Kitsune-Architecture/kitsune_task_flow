/// Barrel del Dominio `failures/`.
///
/// Define la base sellada de la taxonomía de fallos y compone los tipos
/// concretos del contenedor Genérico mediante `part`. Se usa `part`/`part of`
/// porque Dart exige que los subtipos de una clase `sealed` vivan en la misma
/// librería (así se conserva la resolución exhaustiva).
///
/// Son los cinco tipos de la Base. Un fallo que necesite decir algo más que su
/// tipo lleva **una clave** (§5.3): un código de su dominio
/// ([KeyFailuresResponseRule]), o un tipo propio que refina uno de los cinco y
/// vive aquí, junto a ellos (§4.3).
library;

part 'container/not_found_failures_response_rule.dart';
part 'container/validation_failures_response_rule.dart';
part 'container/too_long_validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';
part 'container/key_failures_response_rule.dart';

// #region taxonomy
/// Base de la taxonomía de fallos. Sellada para permitir resolución exhaustiva.
///
/// **Un fallo no lleva frases para personas** (§5.3): `core/` decide **por qué**
/// falló, y la interfaz decide **cómo decirlo**. La clave entra por un
/// constructor con nombre (`.keyed`) porque Dart no deja mezclar parámetros
/// opcionales posicionales con nombrados, y el mensaje de la 2.0 era posicional.
sealed class FailuresResponseRule {
  /// Un fallo que solo dice su tipo, o la forma de la 2.0 con su [message].
  const FailuresResponseRule([this.message = '']) : key = null;

  /// Un fallo con **el código de su dominio**, que dice por qué ocurrió.
  const FailuresResponseRule.keyed(
    KeyFailuresResponseRule this.key, [
    this.message = '',
  ]);

  /// Para un tipo refinado (§4.3), cuyos campos ya dicen por qué: la [key]
  /// dice en qué operación de su dominio ocurrió.
  const FailuresResponseRule._refined(this.key) : message = '';

  /// **Técnico, para el registro; nunca se muestra.** Vacío, salvo que le añada
  /// algo al registro, que ya guarda la excepción.
  final String message;

  /// El código del dominio que dice por qué falló, o `null` si basta el tipo.
  final KeyFailuresResponseRule? key;

  /// Técnico, para el registro: el tipo, la clave y el mensaje. Nunca una frase
  /// para una persona.
  @override
  String toString() => [
    '$runtimeType',
    if (key != null) '$key',
    if (message.isNotEmpty) message,
  ].join(' · ');
}

// #endregion taxonomy
