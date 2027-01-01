part of '../button_component_shared.dart';

// #region settings
/// How a [ButtonComponentShared] behaves.
final class SettingsButtonShared {
  /// Constructor.
  const SettingsButtonShared({
    this.waits = false,
    this.duration = const Duration(milliseconds: 120),
  });

  /// Whether it waits for what it does to finish: meanwhile it shows the
  /// progress and cannot be pressed again.
  final bool waits;

  /// How long the animation takes on the way in, and as long again on the way
  /// back.
  final Duration duration;
}

// #endregion settings
