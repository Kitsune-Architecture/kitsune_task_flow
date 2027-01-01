part of '../button_component_shared.dart';

// #region animation
/// How a [ButtonComponentShared] moves when pressed.
///
/// It is a closed class: its variants are private, and outside the component
/// they are only chosen, with its constructors. **A new animation is one more
/// variant in this file**, and the button does not change.
sealed class AnimationButtonShared {
  const AnimationButtonShared._();

  /// The one of every button that does not choose another. **Changing it here
  /// changes it in the whole application.**
  const factory AnimationButtonShared.standard() = _ScaleAnimationButtonShared;

  /// It shrinks to [scale] times its size.
  const factory AnimationButtonShared.scale({double scale}) =
      _ScaleAnimationButtonShared;

  /// It sinks [depth] pixels, like a key.
  const factory AnimationButtonShared.sink({double depth}) =
      _SinkAnimationButtonShared;

  /// It fades to [opacity].
  const factory AnimationButtonShared.fade({double opacity}) =
      _FadeAnimationButtonShared;

  /// It does not move.
  const factory AnimationButtonShared.none() = _NoneAnimationButtonShared;

  /// [child] with this animation, according to how pressed it is: [press] goes
  /// from 0 to 1.
  Widget _around(Animation<double> press, Widget child);
}

final class _ScaleAnimationButtonShared extends AnimationButtonShared {
  const _ScaleAnimationButtonShared({this.scale = 0.94}) : super._();

  final double scale;

  @override
  Widget _around(Animation<double> press, Widget child) => ScaleTransition(
    scale: press.drive(Tween(begin: 1, end: scale)),
    child: child,
  );
}

final class _SinkAnimationButtonShared extends AnimationButtonShared {
  const _SinkAnimationButtonShared({this.depth = 3}) : super._();

  final double depth;

  @override
  Widget _around(Animation<double> press, Widget child) => AnimatedBuilder(
    animation: press,
    builder: (_, child) => Transform.translate(
      offset: Offset(0, depth * press.value),
      child: child,
    ),
    child: child,
  );
}

final class _FadeAnimationButtonShared extends AnimationButtonShared {
  const _FadeAnimationButtonShared({this.opacity = 0.6}) : super._();

  final double opacity;

  @override
  Widget _around(Animation<double> press, Widget child) => FadeTransition(
    opacity: press.drive(Tween(begin: 1, end: opacity)),
    child: child,
  );
}

final class _NoneAnimationButtonShared extends AnimationButtonShared {
  const _NoneAnimationButtonShared() : super._();

  @override
  Widget _around(Animation<double> press, Widget child) => child;
}

// #endregion animation
