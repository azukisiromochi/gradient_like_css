import 'package:flutter/painting.dart';

import 'radial_spec.dart';

/// The [RadialGradient] that `radialGradient()` and
/// `repeatingRadialGradient()` return. It paints exactly as a browser paints
/// the same CSS.
///
/// The size of a CSS radial gradient depends on the box it fills. For
/// example, the default `farthest-corner` reaches the corner farthest from
/// the center, and an `ellipse` has the shape of the box. A plain
/// [RadialGradient] can't do that, so this class works out the gradient
/// again for each box in [createShader].
///
/// You can use it anywhere Flutter takes a [Gradient] or a
/// [RadialGradient], such as a [BoxDecoration].
///
/// The [center], [radius], [colors], [stops] and [transform] that it
/// inherits describe the gradient on a 100 x 100 box. Painting always uses
/// the real size of the box.
///
/// When it is blended with another gradient, as an `AnimatedContainer`
/// does, the first gradient fades out and the second fades in.
///
/// Objects of this class can't change, so it is safe to share them.
class CssRadialGradient extends RadialGradient {
  CssRadialGradient._(this._spec, RadialGradient approximation)
      : super(
          center: approximation.center,
          radius: approximation.radius,
          colors: approximation.colors,
          stops: approximation.stops,
          tileMode: approximation.tileMode,
          transform: approximation.transform,
        );

  final RadialGradientSpec _spec;

  /// Whether this gradient repeats, as a CSS `repeating-radial-gradient()`
  /// does.
  bool get isRepeating => _spec.repeating;

  /// Returns the plain [RadialGradient] that paints exactly like this one on
  /// a box of [size].
  ///
  /// The result is only right for that size. Use it when you need a plain
  /// [RadialGradient], for example to paint with a [Paint] yourself.
  RadialGradient resolve(Size size) {
    final last = _lastResolved[this];
    if (last != null && last.$1 == size) {
      return last.$2;
    }
    final resolved = _spec.resolve(size);
    _lastResolved[this] = (size, resolved);
    return resolved;
  }

  /// This gradient written as CSS, such as
  /// `radial-gradient(ellipse farthest-corner at 50% 50%, #ff0000, #0000ff)`.
  ///
  /// Colors are written as hex codes, and the shape, the size and the
  /// center are always written out.
  String toCss() => _spec.toCss();

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    return resolve(rect.size).createShader(rect, textDirection: textDirection);
  }

  @override
  CssRadialGradient scale(double factor) {
    return createCssRadialGradient(_spec.withAlphaScaled(factor));
  }

  @override
  Gradient? lerpFrom(Gradient? a, double t) {
    if (a == null) {
      return scale(t);
    }
    // Fade one out and the other in, because the shapes can't be blended
    // without the size of the box.
    return null;
  }

  @override
  Gradient? lerpTo(Gradient? b, double t) {
    if (b == null) {
      return scale(1.0 - t);
    }
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other.runtimeType == runtimeType &&
        other is CssRadialGradient &&
        other._spec == _spec;
  }

  @override
  int get hashCode => _spec.hashCode;

  @override
  String toString() => 'CssRadialGradient(${toCss()})';
}

// Remembers the last result of CssRadialGradient.resolve for each gradient,
// because a box is usually painted many times at the same size.
final _lastResolved = Expando<(Size, RadialGradient)>();

/// Makes a [CssRadialGradient]. This is for the package's own use and isn't
/// exported.
CssRadialGradient createCssRadialGradient(RadialGradientSpec spec) {
  return CssRadialGradient._(spec, spec.resolve(const Size.square(100)));
}
