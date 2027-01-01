/// Barrel of the `interface/` layer.
///
/// It exposes what whoever is outside the layer needs (§3.3): the application,
/// for `main.dart`; `shared/`, for the tests, which swap the injections for
/// doubles; and `layouts/`, for the screenshots, which paint a page on its own.
library;

export 'app/app_interface.dart';
export 'layouts/layouts_interface.dart';
export 'shared/shared_interface.dart';
