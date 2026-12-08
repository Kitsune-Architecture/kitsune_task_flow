part of '../failures_responses_rules.dart';

/// Fallo: conflicto con el estado actual (por ejemplo, un duplicado).
final class ConflictFailuresResponseRule extends FailuresResponseRule {
  /// El fallo con solo su tipo, o con un [message] técnico para el registro.
  const ConflictFailuresResponseRule([super.message]);

  /// El fallo con **el código de su dominio** que dice por qué ([key]).
  const ConflictFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
