part of '../button_component_shared.dart';

// #region settings
/// Cómo se comporta un [ButtonComponentShared].
final class SettingsButtonShared {
  /// Constructor.
  const SettingsButtonShared({
    this.waits = false,
    this.duration = const Duration(milliseconds: 120),
  });

  /// Si espera a que termine lo que hace: mientras tanto enseña el progreso y no
  /// se puede volver a pulsar.
  final bool waits;

  /// Cuánto tarda la animación en la ida, y otro tanto en la vuelta.
  final Duration duration;
}

// #endregion settings
