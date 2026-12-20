/// Constantes globales de la aplicación.
///
/// Dominio `app` dentro de la Estructura `constants/` de la capa `configs/`.
/// Es el único archivo real del Dominio, así que actúa como su **barrel
/// compuesto**: contiene el elemento principal y es el punto de acceso público
/// del Dominio. No se crea un barrel de Dominio aparte ni un `container/`.
class AppConstantConfig {
  const AppConstantConfig._();

  /// Nombre visible de la aplicación.
  static const String applicationName = 'Kitsune Task Flow';

  /// Versión de la aplicación.
  static const String applicationVersion = '3.0.0';
}
