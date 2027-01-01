part of '../button_component_shared.dart';

// #region theme
/// The colours of a [ButtonComponentShared], by its weight on its screen. They
/// come from the theme of the application: here it is only said which ones.
final class ThemeButtonShared {
  /// The main action: the background, with the colour of the application.
  const ThemeButtonShared.filled() : _quiet = false;

  /// The action that goes with another: no background.
  const ThemeButtonShared.quiet() : _quiet = true;

  final bool _quiet;

  ButtonStyle _styleOf(ColorScheme scheme) => FilledButton.styleFrom(
    backgroundColor: _quiet ? Colors.transparent : scheme.primary,
    foregroundColor: _quiet ? scheme.primary : scheme.onPrimary,
  );
}

// #endregion theme
