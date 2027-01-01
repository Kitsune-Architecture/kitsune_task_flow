part of '../failures_responses_rules.dart';

/// Failure: conflict with the current state (for example, a duplicate).
final class ConflictFailuresResponseRule extends FailuresResponseRule {
  /// The failure with only its type, or with a technical [message] for the log.
  const ConflictFailuresResponseRule([super.message]);

  /// The failure with **the code of its domain** that says why ([key]).
  const ConflictFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
