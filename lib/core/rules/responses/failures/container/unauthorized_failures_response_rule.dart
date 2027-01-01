part of '../failures_responses_rules.dart';

/// Failure: not authorized. Part of the taxonomy of the Base; this local app
/// does not use it (it applies to contexts with authentication).
final class UnauthorizedFailuresResponseRule extends FailuresResponseRule {
  /// The failure with only its type, or with a technical [message] for the log.
  const UnauthorizedFailuresResponseRule([super.message]);

  /// The failure with **the code of its domain** that says why ([key]).
  const UnauthorizedFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
