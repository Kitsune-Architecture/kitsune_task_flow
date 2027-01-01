/// Global constants of the application.
///
/// Domain `app` of the structure `constants/`, in the `configs/` layer. It is
/// the only real file of the domain, so it acts as its **composite barrel**: it
/// holds the main element and is the public access point of the domain. Neither
/// a separate domain barrel nor a `container/` is created.
class AppConstantConfig {
  const AppConstantConfig._();

  /// Visible name of the application.
  static const String applicationName = 'Kitsune Task Flow';

  /// Version of the application.
  static const String applicationVersion = '3.0.0';
}
