part of '../failures_responses_rules.dart';

/// Fallo: error de infraestructura (por ejemplo, una excepción de la base de
/// datos capturada en la frontera de error del service use).
final class InfrastructureFailuresResponseRule extends FailuresResponseRule {
  /// Constructor.
  const InfrastructureFailuresResponseRule(super.message);
}
