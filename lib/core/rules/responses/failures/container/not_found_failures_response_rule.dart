part of '../failures_responses_rules.dart';

/// Fallo: la entidad solicitada no existe.
final class NotFoundFailuresResponseRule extends FailuresResponseRule {
  /// El fallo con solo su tipo, o con un [message] técnico para el registro.
  const NotFoundFailuresResponseRule([super.message]);

  /// El fallo con **el código de su dominio** que dice por qué ([key]).
  const NotFoundFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
