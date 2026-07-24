part of '../failures_responses_rules.dart';

/// Fallo: conflicto con el estado actual (por ejemplo, un duplicado).
final class ConflictFailuresResponseRule extends FailuresResponseRule {
  /// Constructor.
  const ConflictFailuresResponseRule(super.message);
}
