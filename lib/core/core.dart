/// Barrel de la capa `core/`.
///
/// Expone las abstracciones (`rules/`) y las implementaciones (`uses/`) que
/// `interface/` necesita: los consumers y data rules para consumir, las
/// respuestas para resolver, y los service uses para que los injections los
/// compongan. La sub-capa `infra/` NO se re-exporta: es interna a `core/` y solo
/// la tocan los service uses.
library;

export 'rules/rules_core.dart';
export 'uses/uses_core.dart';
