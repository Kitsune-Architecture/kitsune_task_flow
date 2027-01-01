/// Barrel of the structure `constants/`.
///
/// Each of its domains (`app`, `assets`) has a single real file, which acts as
/// its composite barrel: no separate domain barrels are created, so this
/// structure exports them directly.
library;

export 'app/app_constant_config.dart';
export 'assets/assets_constant_config.dart';
