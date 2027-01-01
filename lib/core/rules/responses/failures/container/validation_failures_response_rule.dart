part of '../failures_responses_rules.dart';

/// Failure: the input data does not meet a rule of the domain.
final class ValidationFailuresResponseRule extends FailuresResponseRule {
  /// The failure with only its type, or with a technical [message] for the log.
  const ValidationFailuresResponseRule([super.message]);

  /// The failure with **the code of its domain** that says why ([key]).
  const ValidationFailuresResponseRule.keyed(super.key, [super.message])
    : super.keyed();

  /// For a type that refines this one (§4.3), with its own fields.
  const ValidationFailuresResponseRule._refined(super.key) : super._refined();
}
