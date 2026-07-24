/// Barrel de la Estructura `constants/`.
///
/// Sus Dominios (`app`, `assets`) tienen un único archivo real cada uno, que
/// actúa como su barrel compuesto: no se crean barrels de Dominio aparte, por
/// eso esta Estructura los exporta directamente.
library;

export 'app/app_constant_config.dart';
export 'assets/assets_constant_config.dart';
