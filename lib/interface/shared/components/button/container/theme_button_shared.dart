part of '../button_component_shared.dart';

// #region theme
/// Los colores de un [ButtonComponentShared], por lo que pesa en su pantalla.
/// Salen del tema de la aplicación: aquí solo se dice cuáles.
final class ThemeButtonShared {
  /// La acción principal: el fondo, con el color de la aplicación.
  const ThemeButtonShared.filled() : _quiet = false;

  /// La acción que acompaña a otra: sin fondo.
  const ThemeButtonShared.quiet() : _quiet = true;

  final bool _quiet;

  ButtonStyle _styleOf(ColorScheme scheme) => FilledButton.styleFrom(
    backgroundColor: _quiet ? Colors.transparent : scheme.primary,
    foregroundColor: _quiet ? scheme.primary : scheme.onPrimary,
  );
}

// #endregion theme
