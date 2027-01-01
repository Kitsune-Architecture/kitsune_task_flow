/// Paths of the application's assets.
///
/// Domain `assets` of the structure `constants/`, in the `configs/` layer. The
/// physical file lives at the root of the project (`assets/`, not a container,
/// outside the three layers); only its paths live here, which are global
/// technical configuration. It is the only real file of the domain, so it acts
/// as its composite barrel.
class AssetsConstantConfig {
  const AssetsConstantConfig._();

  /// Kitsune Architecture logo.
  static const String logo = 'assets/images/logo_kitsune_architecture.png';
}
