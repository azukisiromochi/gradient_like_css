import 'package:flutter/painting.dart';

import 'gradient_spec.dart';

/// The [LinearGradient] that `linearGradient()` and
/// `repeatingLinearGradient()` return. It paints exactly as a browser paints
/// the same CSS.
///
/// CSS works out a gradient from the size of the box it fills: the angle of
/// a `to top right` gradient, the length of the gradient line, and where a
/// `px` stop falls on it. A plain [LinearGradient] can't do that, so this
/// class works out the gradient again for each box in [createShader].
///
/// You can use it anywhere Flutter takes a [Gradient] or a
/// [LinearGradient], such as a [BoxDecoration].
///
/// The [begin], [end], [colors] and [stops] that it inherits describe the
/// gradient on a 100 x 100 box. Flutter only reads them in a few places,
/// such as `copyWith()`. Painting always uses the real size of
/// the box. Blending two of these gradients, as an `AnimatedContainer` does,
/// also uses the real size.
///
/// Objects of this class can't change, so it is safe to share them.
class CssLinearGradient extends LinearGradient {
  CssLinearGradient._(this._spec, LinearGradient approximation)
      : super(
          begin: approximation.begin,
          end: approximation.end,
          colors: approximation.colors,
          stops: approximation.stops,
          tileMode: approximation.tileMode,
        );

  final GradientSpec _spec;

  /// Whether this gradient repeats, as a CSS `repeating-linear-gradient()`
  /// does.
  bool get isRepeating => _spec.repeating;

  /// Returns the plain [LinearGradient] that paints exactly like this one on
  /// a box of [size].
  ///
  /// The result is only right for that size. Use it when you need a plain
  /// [LinearGradient], for example to paint with a [Paint] yourself.
  LinearGradient resolve(Size size) {
    final last = _lastResolved[this];
    if (last != null && last.$1 == size) {
      return last.$2;
    }
    final resolved = _spec.resolve(size);
    _lastResolved[this] = (size, resolved);
    return resolved;
  }

  /// This gradient written as CSS, such as
  /// `linear-gradient(45deg, #ff0000, #0000ff)`.
  ///
  /// Colors are written as hex codes. A gradient made from the list form
  /// with an [Alignment] that has no CSS equivalent writes it as
  /// `to Alignment(...)`.
  String toCss() => _spec.toCss();

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    return resolve(rect.size).createShader(rect, textDirection: textDirection);
  }

  @override
  CssLinearGradient scale(double factor) {
    return createCssLinearGradient(_spec.withAlphaScaled(factor));
  }

  @override
  Gradient? lerpFrom(Gradient? a, double t) {
    if (a == null) {
      return scale(t);
    }
    if (a is LinearGradient) {
      return _lerp(a, this, t);
    }
    return super.lerpFrom(a, t);
  }

  @override
  Gradient? lerpTo(Gradient? b, double t) {
    if (b == null) {
      return scale(1.0 - t);
    }
    if (b is LinearGradient) {
      return _lerp(this, b, t);
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other.runtimeType == runtimeType &&
        other is CssLinearGradient &&
        other._spec == _spec;
  }

  @override
  int get hashCode => _spec.hashCode;

  @override
  String toString() => 'CssLinearGradient(${toCss()})';
}

// Remembers the last result of CssLinearGradient.resolve for each gradient,
// because a box is usually painted many times at the same size. It lives
// outside the class, so the gradients themselves never change.
final _lastResolved = Expando<(Size, LinearGradient)>();

/// Makes a [CssLinearGradient]. This is for the package's own use and isn't
/// exported.
CssLinearGradient createCssLinearGradient(GradientSpec spec) {
  return CssLinearGradient._(spec, spec.resolve(const Size.square(100)));
}

/// Blends [a] into [b], working out each for the real box when painting.
LinearGradient _lerp(LinearGradient a, LinearGradient b, double t) {
  if (t == 0) {
    return a;
  }
  if (t == 1) {
    return b;
  }
  return _SizedLerpGradient(a, b, t);
}

/// Resolves [gradient] for a box of [size] if it depends on the size.
LinearGradient _resolveFor(LinearGradient gradient, Size size) {
  if (gradient is CssLinearGradient) {
    return gradient.resolve(size);
  }
  if (gradient is _SizedLerpGradient) {
    return gradient._resolve(size);
  }
  return gradient;
}

/// A blend of two linear gradients, at least one of which depends on the
/// size of the box. It blends them for each box in [createShader].
class _SizedLerpGradient extends LinearGradient {
  _SizedLerpGradient._(this._a, this._b, this._t, LinearGradient blended)
      : super(
          begin: blended.begin,
          end: blended.end,
          colors: blended.colors,
          stops: blended.stops,
          tileMode: blended.tileMode,
        );

  factory _SizedLerpGradient(LinearGradient a, LinearGradient b, double t) {
    return _SizedLerpGradient._(a, b, t, LinearGradient.lerp(a, b, t)!);
  }

  final LinearGradient _a;
  final LinearGradient _b;
  final double _t;

  LinearGradient _resolve(Size size) {
    return LinearGradient.lerp(
      _resolveFor(_a, size),
      _resolveFor(_b, size),
      _t,
    )!;
  }

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    return _resolve(rect.size).createShader(rect, textDirection: textDirection);
  }

  @override
  LinearGradient scale(double factor) {
    return _SizedLerpGradient(_a.scale(factor), _b.scale(factor), _t);
  }

  @override
  Gradient? lerpFrom(Gradient? a, double t) {
    if (a is LinearGradient) {
      return _lerp(a, this, t);
    }
    return super.lerpFrom(a, t);
  }

  @override
  Gradient? lerpTo(Gradient? b, double t) {
    if (b is LinearGradient) {
      return _lerp(this, b, t);
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is _SizedLerpGradient &&
        other._a == _a &&
        other._b == _b &&
        other._t == _t;
  }

  @override
  int get hashCode => Object.hash(_a, _b, _t);
}
