part of '../failures_responses_rules.dart';

/// Failure: the requested entity does not exist.
final class NotFoundFailuresResponseRule extends FailuresResponseRule {
  /// The failure with only its type, or with a technical [message] for the log.
  const NotFoundFailuresResponseRule([super.message]);

  /// The failure with **the code of its domain** that says why ([key]).
  const NotFoundFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
