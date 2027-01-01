/// Barrel of the domain `failures/`.
///
/// It defines the sealed base of the taxonomy of failures and composes the
/// concrete types of the generic container through `part`. `part`/`part of` is
/// used because Dart requires the subtypes of a `sealed` class to live in the
/// same library (this is how exhaustive resolution is kept).
///
/// They are the five types of the Base. A failure that needs to say more than
/// its type carries **a key** (§5.3): a code of its domain
/// ([KeyFailuresResponseRule]), or a type of its own that refines one of the
/// five and lives here, next to them (§4.3).
library;

part 'container/not_found_failures_response_rule.dart';
part 'container/validation_failures_response_rule.dart';
part 'container/too_long_validation_failures_response_rule.dart';
part 'container/conflict_failures_response_rule.dart';
part 'container/unauthorized_failures_response_rule.dart';
part 'container/infrastructure_failures_response_rule.dart';
part 'container/key_failures_response_rule.dart';

// #region taxonomy
/// Base of the taxonomy of failures. Sealed to allow exhaustive resolution.
///
/// **A failure carries no sentences for people** (§5.3): `core/` decides
/// **why** it failed, and the interface decides **how to say it**. The key
/// comes in through a named constructor (`.keyed`) because Dart does not allow
/// mixing optional positional parameters with named ones, and the message of
/// 2.0 was positional.
sealed class FailuresResponseRule {
  /// A failure that only says its type, or the 2.0 form with its [message].
  const FailuresResponseRule([this.message = '']) : key = null;

  /// A failure with **the code of its domain**, which says why it happened.
  const FailuresResponseRule.keyed(
    KeyFailuresResponseRule this.key, [
    this.message = '',
  ]);

  /// For a refined type (§4.3), whose fields already say why: the [key] says in
  /// which operation of its domain it happened.
  const FailuresResponseRule._refined(this.key) : message = '';

  /// **Technical, for the log; never shown.** Empty, unless it adds something
  /// to the log, which already keeps the exception.
  final String message;

  /// The code of the domain that says why it failed, or `null` if the type is
  /// enough.
  final KeyFailuresResponseRule? key;

  /// Technical, for the log: the type, the key and the message. Never a
  /// sentence for a person.
  @override
  String toString() => [
    '$runtimeType',
    if (key != null) '$key',
    if (message.isNotEmpty) message,
  ].join(' · ');
}

// #endregion taxonomy
