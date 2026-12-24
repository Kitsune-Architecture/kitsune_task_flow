part of '../button_component_shared.dart';

// #region animation
/// Cómo se mueve un [ButtonComponentShared] al pulsarlo.
///
/// Es una clase cerrada: sus variantes son privadas, y fuera del componente
/// solo se eligen, con sus constructores. **Una animación nueva es una variante
/// más en este archivo**, y el botón no cambia.
sealed class AnimationButtonShared {
  const AnimationButtonShared._();

  /// La de todos los botones que no eligen otra. **Cambiarla aquí la cambia en
  /// toda la aplicación.**
  const factory AnimationButtonShared.standard() = _ScaleAnimationButtonShared;

  /// Se encoge hasta [scale] veces su tamaño.
  const factory AnimationButtonShared.scale({double scale}) =
      _ScaleAnimationButtonShared;

  /// Se hunde [depth] píxeles, como una tecla.
  const factory AnimationButtonShared.sink({double depth}) =
      _SinkAnimationButtonShared;

  /// Se atenúa hasta [opacity].
  const factory AnimationButtonShared.fade({double opacity}) =
      _FadeAnimationButtonShared;

  /// No se mueve.
  const factory AnimationButtonShared.none() = _NoneAnimationButtonShared;

  /// [child] con esta animación, según lo pulsado que esté: [press] va de 0 a 1.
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
