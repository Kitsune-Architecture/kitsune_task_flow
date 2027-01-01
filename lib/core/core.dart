/// Barrel of the `core/` layer.
///
/// It exposes the abstractions (`rules/`) and the implementations (`uses/`)
/// that `interface/` needs: the consumers and data rules to consume, the
/// responses to resolve, and the service uses for the injections to compose
/// them. `infra/` is NOT re-exported: it is internal to `core/` and only the
/// service uses touch it.
library;

export 'rules/rules_core.dart';
export 'uses/uses_core.dart';
