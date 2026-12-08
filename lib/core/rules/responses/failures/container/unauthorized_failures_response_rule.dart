part of '../failures_responses_rules.dart';

/// Fallo: no autorizado. Presente en la taxonomía de la Base; esta app local
/// no lo usa (aplica a contextos con autenticación).
final class UnauthorizedFailuresResponseRule extends FailuresResponseRule {
  /// El fallo con solo su tipo, o con un [message] técnico para el registro.
  const UnauthorizedFailuresResponseRule([super.message]);

  /// El fallo con **el código de su dominio** que dice por qué ([key]).
  const UnauthorizedFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
