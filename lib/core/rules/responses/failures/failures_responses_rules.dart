/// Barrel del Dominio `failures/`.
///
/// Define la base sellada de la taxonomía de fallos y compone los tipos
/// concretos del contenedor Genérico mediante `part`. Se usa `part`/`part of`
/// porque Dart exige que los subtipos de una clase `sealed` vivan en la misma
/// librería (así se conserva la resolución exhaustiva).
library;

part 'container/not_found_failures_response_rule.dart';
part 'container/validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';

/// Base de la taxonomía de fallos. Sellada para permitir resolución exhaustiva.
sealed class FailuresResponseRule {
  /// Mensaje del fallo.
  final String message;

  /// Constructor base.
  const FailuresResponseRule(this.message);
}
