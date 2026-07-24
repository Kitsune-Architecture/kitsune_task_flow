part of '../failures_responses_rules.dart';

/// Fallo: no autorizado. Presente en la taxonomía base; no se ejercita en esta
/// app local (aplica a contextos con autenticación).
final class UnauthorizedFailuresResponseRule extends FailuresResponseRule {
  /// Constructor.
  const UnauthorizedFailuresResponseRule(super.message);
}
