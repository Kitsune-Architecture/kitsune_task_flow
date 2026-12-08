part of '../failures_responses_rules.dart';

/// Fallo: un texto supera su largo máximo.
///
/// **Es una validación, no un sexto tipo** (§4.3): refina
/// [ValidationFailuresResponseRule], así que quien resuelve por los cinco tipos
/// lo sigue viendo como una validación, y quien necesita más lo distingue por
/// su tipo. **Lleva el dato, no la frase**: el [limit] con que la interfaz
/// escribe la suya, y una [key] que dice qué texto era.
final class TooLongValidationFailuresResponseRule
    extends ValidationFailuresResponseRule {
  /// Constructor.
  const TooLongValidationFailuresResponseRule(
    KeyFailuresResponseRule super.key, {
    required this.limit,
  }) : super._refined();

  /// El largo máximo, en caracteres.
  final int limit;
}
