/// Barrel de la capa `interface/`.
///
/// Expone lo que necesita quien está fuera de la capa (§3.3): la aplicación,
/// para `main.dart`; `shared/`, para las pruebas, que cambian los injections
/// por dobles; y `layouts/`, para las capturas, que pintan una página sola.
library;

export 'app/app_interface.dart';
export 'layouts/layouts_interface.dart';
export 'shared/shared_interface.dart';
