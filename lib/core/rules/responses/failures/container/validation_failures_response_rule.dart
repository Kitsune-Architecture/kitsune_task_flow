part of '../failures_responses_rules.dart';

/// Fallo: los datos de entrada no cumplen una regla del dominio.
final class ValidationFailuresResponseRule extends FailuresResponseRule {
  /// El fallo con solo su tipo, o con un [message] técnico para el registro.
  const ValidationFailuresResponseRule([super.message]);

  /// El fallo con **el código de su dominio** que dice por qué ([key]).
  const ValidationFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();

  /// Para un tipo que refina este (§4.3), con sus propios campos.
  const ValidationFailuresResponseRule._refined(super.key) : super._refined();
}
