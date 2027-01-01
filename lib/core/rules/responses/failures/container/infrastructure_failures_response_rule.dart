part of '../failures_responses_rules.dart';

/// Failure: the infrastructure could not respond. What is caught is logged at
/// the error boundary of the service and does not travel in the failure (§5.3).
final class InfrastructureFailuresResponseRule extends FailuresResponseRule {
  /// The failure with only its type, or with a technical [message] for the log.
  const InfrastructureFailuresResponseRule([super.message]);

  /// The failure with **the code of its domain** that says why ([key]).
  const InfrastructureFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();
}
