/// Composite barrel of the structure `responses/`.
///
/// It holds the algebraic type of the universal response of the system
/// (`ResponseRule<T>`, `SuccessResponseRule`, `FailureResponseRule`, `Unit`)
/// and re-exports the taxonomy of typed failures of the domain `failures/`.
library;

import 'failures/failures_responses_rules.dart';

export 'failures/failures_responses_rules.dart';

// #region response
/// Algebraic type of the system's response. It is the only return type of every
/// `Service Use`: it is always resolved with `.resolve()`.
sealed class ResponseRule<T> {
  /// Base constructor.
  const ResponseRule();

  /// `true` if the operation succeeded.
  bool get isSuccess;

  /// `true` if the operation failed.
  bool get isFailure => !isSuccess;

  /// Resolves the response through its two branches. The only authorized way to
  /// consume a `ResponseRule<T>` (native pattern matching is not used).
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });

  /// Asks for the next operation **only if this one went well**; otherwise its
  /// failure passes through as it is and the next one is not called.
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  );

  /// The same response with other data; a failure stays the same.
  ResponseRule<R> map<R>(R Function(T data) convert);
}
// #endregion response

/// Successful operation: carries the data and an optional message.
final class SuccessResponseRule<T> extends ResponseRule<T> {
  /// Resulting data.
  final T data;

  /// Optional message.
  final String? message;

  /// Constructor.
  const SuccessResponseRule({required this.data, this.message});

  @override
  bool get isSuccess => true;

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  }) => onSuccess(data, message);

  @override
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  ) => next(data);

  @override
  ResponseRule<R> map<R>(R Function(T data) convert) =>
      SuccessResponseRule(data: convert(data), message: message);
}

/// Failed operation: wraps a typed failure of the taxonomy.
final class FailureResponseRule<T> extends ResponseRule<T> {
  /// Typed failure.
  final FailuresResponseRule failure;

  /// Constructor.
  const FailureResponseRule({required this.failure});

  @override
  bool get isSuccess => false;

  @override
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  }) => onFailure(failure);

  @override
  Future<ResponseRule<R>> andThen<R>(
    Future<ResponseRule<R>> Function(T data) next,
  ) async => FailureResponseRule(failure: failure);

  @override
  ResponseRule<R> map<R>(R Function(T data) convert) =>
      FailureResponseRule(failure: failure);
}

// #region unit
/// Sentinel type with no payload. It is used as `ResponseRule<Unit>` in
/// operations that return no data (deleting, updating with no return). It
/// replaces `void`.
final class Unit {
  const Unit._();
}

/// Single instance of [Unit].
const unit = Unit._();
// #endregion unit
