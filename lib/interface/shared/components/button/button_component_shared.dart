import 'dart:async';

import 'package:flutter/material.dart';

part 'container/animation_button_shared.dart';
part 'container/settings_button_shared.dart';
part 'container/theme_button_shared.dart';

// #region component
/// A button with its text, which animates when pressed.
///
/// **It is the head of its folder**: what groups options (the theme, the
/// settings and the animation) is in `container/`, as part of this file.
/// Whoever uses it imports only this one, and passes only what they want to
/// change.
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

  /// What it says, already written.
  final String label;

  /// What happens when it is pressed. If it takes time, it returns its
  /// `Future`.
  final FutureOr<void> Function() onPressed;

  /// Its colours.
  final ThemeButtonShared theme;

  /// How it behaves.
  final SettingsButtonShared settings;

  /// How it moves when pressed.
  final AnimationButtonShared animation;

  @override
  State<ButtonComponentShared> createState() => _ButtonComponentSharedState();
}

class _ButtonComponentSharedState extends State<ButtonComponentShared>
    with SingleTickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();

  /// How pressed it is: 0, released; 1, all the way down.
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

  /// It follows the finger. A quick tap is seen too: the way in finishes before
  /// the way back starts.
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
    // Whoever asks for less motion on their device does not see it, whatever
    // the user of the button chooses.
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

  /// What it shows while it waits, with its text for whoever does not see it.
  Widget _progress() => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      semanticsLabel: widget.label,
    ),
  );
}

// #endregion component
