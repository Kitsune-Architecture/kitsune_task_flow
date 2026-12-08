part of '../failures_responses_rules.dart';

/// Fallo: la infraestructura no pudo responder. Lo capturado se registra en la
/// frontera de error del service y no viaja en el fallo (§5.3).
final class InfrastructureFailuresResponseRule extends FailuresResponseRule {
  /// El fallo con solo su tipo, o con un [message] técnico para el registro.
  const InfrastructureFailuresResponseRule([super.message]);

  /// El fallo con **el código de su dominio** que dice por qué ([key]).
  const InfrastructureFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
