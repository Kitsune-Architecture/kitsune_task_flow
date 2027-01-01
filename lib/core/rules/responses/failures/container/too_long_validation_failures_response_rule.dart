part of '../failures_responses_rules.dart';

/// Failure: a text exceeds its maximum length.
///
/// **It is a validation, not a sixth type** (§4.3): it refines
/// [ValidationFailuresResponseRule], so whoever resolves by the five types
/// still sees it as a validation, and whoever needs more tells it apart by its
/// type. **It carries the data, not the sentence**: the [limit] the interface
/// writes its own with, and a [key] that says which text it was.
final class TooLongValidationFailuresResponseRule
    extends ValidationFailuresResponseRule {
  /// Constructor.
  const TooLongValidationFailuresResponseRule(
    KeyFailuresResponseRule super.key, {
    required this.limit,
  }) : super._refined();

  /// The maximum length, in characters.
  final int limit;
}
