part of '../failures_responses_rules.dart';

/// Fallo: los datos de entrada no son válidos. Puede transportar los campos
/// concretos que fallaron.
final class ValidationFailuresResponseRule extends FailuresResponseRule {
  /// Campos inválidos (campo -> motivo), opcional.
  final Map<String, String> fields;

  /// Constructor.
  const ValidationFailuresResponseRule(super.message, {this.fields = const {}});
}
