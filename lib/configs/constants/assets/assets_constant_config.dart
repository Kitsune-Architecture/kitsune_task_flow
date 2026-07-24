/// Rutas de los assets de la aplicación.
///
/// Dominio `assets` dentro de la Estructura `constants/` de la capa `configs/`.
/// El archivo físico vive en la raíz del proyecto (`assets/`, zona no
/// contenedora, fuera de las tres capas); aquí solo viven sus rutas, que son
/// configuración técnica global. Único archivo real del Dominio, así que actúa
/// como su barrel compuesto.
class AssetsConstantConfig {
  const AssetsConstantConfig._();

  /// Logo de Kitsune Architecture.
  static const String logo = 'assets/images/logo_kitsune_architecture.png';
}
