/// Barrel compuesto de la Estructura `responses/`.
///
/// Contiene el tipo algebraico de respuesta universal del sistema
/// (`ResponseRule<T>`, `SuccessResponseRule`, `FailureResponseRule`, `Unit`) y
/// re-exporta la taxonomía de fallos tipados del Dominio `failures/`.
library;

import 'failures/failures_responses_rules.dart';

export 'failures/failures_responses_rules.dart';

// #region response
/// Tipo algebraico de respuesta del sistema. Es el único tipo de retorno de
/// todo `Service Use`: se resuelve siempre con `.resolve()`.
abstract class ResponseRule<T> {
  /// Constructor base.
  const ResponseRule();

  /// `true` si la operación fue exitosa.
  bool get isSuccess;

  /// `true` si la operación falló.
  bool get isFailure => !isSuccess;

  /// Resuelve la respuesta por sus dos ramas. Única forma autorizada de
  /// consumir un `ResponseRule<T>` (no se usa pattern matching nativo).
  R resolve<R>({
    required R Function(T data, String? message) onSuccess,
    required R Function(FailuresResponseRule failure) onFailure,
  });
}
// #endregion response

/// Operación exitosa: transporta el dato y un mensaje opcional.
final class SuccessResponseRule<T> extends ResponseRule<T> {
  /// Dato resultado.
  final T data;

  /// Mensaje opcional.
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
}

/// Operación fallida: envuelve un fallo tipado de la taxonomía.
final class FailureResponseRule<T> extends ResponseRule<T> {
  /// Fallo tipado.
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
}

// #region unit
/// Tipo centinela sin payload. Se usa como `ResponseRule<Unit>` en operaciones
/// que no retornan datos (eliminar, actualizar sin retorno). Reemplaza a `void`.
final class Unit {
  const Unit._();
}

/// Instancia única de [Unit].
const unit = Unit._();
// #endregion unit
