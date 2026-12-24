import 'dart:async';

import 'package:flutter/material.dart';

part 'container/animation_button_shared.dart';
part 'container/settings_button_shared.dart';
part 'container/theme_button_shared.dart';

// #region component
/// Un botón con su texto, que se anima al pulsarlo.
///
/// **Es la cabeza de su carpeta**: lo que agrupa opciones (el tema, los ajustes
/// y la animación) está en `container/`, como parte de este archivo. Quien lo
/// usa importa solo este, y pasa solo lo que quiere cambiar.
class ButtonComponentShared extends StatefulWidget {
  /// Constructor.
  const ButtonComponentShared({
    required this.label,
    required this.onPressed,
    this.theme = const ThemeButtonShared.filled(),
    this.settings = const SettingsButtonShared(),
    this.animation = const AnimationButtonShared.standard(),
    super.key,
  });

  /// Lo que dice, ya escrito.
  final String label;

  /// Lo que pasa al pulsarlo. Si tarda, devuelve su `Future`.
  final FutureOr<void> Function() onPressed;

  /// Sus colores.
  final ThemeButtonShared theme;

  /// Cómo se comporta.
  final SettingsButtonShared settings;

  /// Cómo se mueve al pulsarlo.
  final AnimationButtonShared animation;

  @override
  State<ButtonComponentShared> createState() => _ButtonComponentSharedState();
}

class _ButtonComponentSharedState extends State<ButtonComponentShared>
    with SingleTickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();

  /// Cuánto está pulsado: 0, suelto; 1, hasta el fondo.
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: widget.settings.duration,
  );
  bool _pressed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_follow);
    _press.addStatusListener(_release);
  }

  @override
  void didUpdateWidget(ButtonComponentShared oldWidget) {
    super.didUpdateWidget(oldWidget);
    _press.duration = widget.settings.duration;
  }

  @override
  void dispose() {
    _states.dispose();
    _press.dispose();
    super.dispose();
  }

  /// Sigue al dedo. Un toque rápido también se ve: la ida se termina antes de
  /// empezar la vuelta.
  void _follow() {
    final pressed = _states.value.contains(WidgetState.pressed);
    if (pressed == _pressed) {
      return;
    }
    _pressed = pressed;
    if (pressed) {
      _press.forward();
    } else {
      _release(_press.status);
    }
  }

  void _release(AnimationStatus status) {
    if (!_pressed && status == AnimationStatus.completed) {
      _press.reverse();
    }
  }

  Future<void> _run() async {
    if (!widget.settings.waits) {
      await widget.onPressed();
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Quien pide menos movimiento en su dispositivo no lo ve, elija lo que
    // elija quien usa el botón.
    final animation = MediaQuery.disableAnimationsOf(context)
        ? const AnimationButtonShared.none()
        : widget.animation;

    return animation._around(
      _press,
      FilledButton(
        style: widget.theme._styleOf(Theme.of(context).colorScheme),
        statesController: _states,
        onPressed: _busy ? null : _run,
        child: _busy ? _progress() : Text(widget.label),
      ),
    );
  }

  /// Lo que enseña mientras espera, con su texto para quien no lo ve.
  Widget _progress() => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      semanticsLabel: widget.label,
    ),
  );
}

// #endregion component
