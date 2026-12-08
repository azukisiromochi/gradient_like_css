import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'css_syntax.dart';
import 'web_colors.dart';

/// An sRGB color. [red], [green] and [blue] go from 0 to 255 and [alpha]
/// from 0 to 1. The values aren't rounded, so that blending stays exact.
@immutable
class RgbaColor {
  /// Creates a color.
  const RgbaColor(this.red, this.green, this.blue, [this.alpha = 1]);

  /// Creates a color from a 32-bit ARGB value, such as `0xFFFF0000`.
  RgbaColor.fromArgb(int argb)
      : red = ((argb >> 16) & 0xFF).toDouble(),
        green = ((argb >> 8) & 0xFF).toDouble(),
        blue = (argb & 0xFF).toDouble(),
        alpha = ((argb >> 24) & 0xFF) / 255;

  /// Fully transparent black, the CSS `transparent`.
  static const transparent = RgbaColor(0, 0, 0, 0);

  /// The red channel, from 0 to 255.
  final double red;

  /// The green channel, from 0 to 255.
  final double green;

  /// The blue channel, from 0 to 255.
  final double blue;

  /// The opacity, from 0 to 1.
  final double alpha;

  /// This color as a Flutter [Color].
  Color toColor() => Color(toArgb());

  /// This color as a 32-bit ARGB value.
  int toArgb() {
    final a = _byte(alpha * 255);
    final r = _byte(red);
    final g = _byte(green);
    final b = _byte(blue);
    return a << 24 | r << 16 | g << 8 | b;
  }

  /// This color with its opacity multiplied by [factor].
  RgbaColor withAlphaScaled(double factor) =>
      RgbaColor(red, green, blue, (alpha * factor).clamp(0.0, 1.0));

  /// Blends [a] and [b] the way CSS does: in sRGB with premultiplied alpha.
  ///
  /// [t] is 0 for [a] and 1 for [b].
  static RgbaColor lerp(RgbaColor a, RgbaColor b, double t) {
    final alpha = a.alpha + (b.alpha - a.alpha) * t;
    if (alpha <= 0) {
      return transparent;
    }
    double channel(double ca, double cb) =>
        (ca * a.alpha + (cb * b.alpha - ca * a.alpha) * t) / alpha;
    return RgbaColor(
      channel(a.red, b.red),
      channel(a.green, b.green),
      channel(a.blue, b.blue),
      alpha,
    );
  }

  /// This color in CSS hex notation, such as `#ff0000` or `#ff000080`.
  String toCss() {
    final argb = toArgb();
    final rgb = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final a = (argb >> 24) & 0xFF;
    if (a == 0xFF) {
      return '#$rgb';
    }
    return '#$rgb${a.toRadixString(16).padLeft(2, '0')}';
  }

  @override
  bool operator ==(Object other) =>
      other is RgbaColor &&
      other.red == red &&
      other.green == green &&
      other.blue == blue &&
      other.alpha == alpha;

  @override
  int get hashCode => Object.hash(red, green, blue, alpha);

  @override
  String toString() => toCss();
}

int _byte(double value) => value.round().clamp(0, 255);

const _supportedColors =
    'Use a color name, a hex code such as #ff8800, rgb(), rgba(), hsl() or '
    'hsla().';

/// Reads a CSS color, such as `red`, `#f80`, `rgb(255 136 0 / 50%)` or
/// `hsl(32deg, 100%, 50%)`. Throws a [FormatException] that points at the
/// problem if [span] isn't a color this package supports.
RgbaColor parseColor(CssSpan span) {
  final text = span.text;
  if (text.startsWith('#')) {
    return _parseHex(span);
  }
  final open = text.indexOf('(');
  if (open >= 0) {
    return _parseFunction(span, open);
  }
  return _parseName(span);
}

RgbaColor _parseHex(CssSpan span) {
  final digits = span.text.substring(1);
  if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(digits) ||
      !const [3, 4, 6, 8].contains(digits.length)) {
    throw span.error(
      'Bad hex color "${span.text}". A hex color has 3, 4, 6 or 8 hex '
      'digits after "#", such as #f80 or #ff8800.',
    );
  }
  final full = digits.length <= 4
      ? digits.split('').map((digit) => '$digit$digit').join()
      : digits;
  final value = int.parse(full, radix: 16);
  if (full.length == 6) {
    return RgbaColor.fromArgb(0xFF000000 | value);
  }
  // #rrggbbaa: move the alpha to the front.
  return RgbaColor.fromArgb((value & 0xFF) << 24 | value >> 8);
}

RgbaColor _parseName(CssSpan span) {
  var name = span.text.toLowerCase();
  if (name == 'transparent') {
    return RgbaColor.transparent;
  }
  if (name == 'rebeccapurple') {
    return RgbaColor.fromArgb(0xFF663399);
  }
  if (name == 'currentcolor') {
    throw span.error(
      'currentColor is not supported, because there is no current color in '
      'Flutter. Use the color itself.',
    );
  }
  // CSS accepts both spellings, such as "grey" and "gray".
  name = name.replaceAll('grey', 'gray');
  final x11Color = WebColors.of(name);
  if (x11Color == X11Colors.None) {
    throw span.error(
      'Unknown color "${span.text}". $_supportedColors',
    );
  }
  return RgbaColor.fromArgb(x11ColorArgb(x11Color));
}

RgbaColor _parseFunction(CssSpan span, int open) {
  final name = span.text.substring(0, open).trim().toLowerCase();
  final close = span.closingParenthesis(span.start + open);
  if (close != span.end - 1) {
    final rest = span.sub(close + 1 - span.start);
    throw rest.error('Unexpected text after "$name()".');
  }
  final inner = span.sub(open + 1, close - span.start).trim();
  switch (name) {
    case 'rgb':
    case 'rgba':
      final (values, alpha) = _readArguments(inner, name);
      return RgbaColor(
        _rgbChannel(values[0]),
        _rgbChannel(values[1]),
        _rgbChannel(values[2]),
        _alpha(alpha),
      );
    case 'hsl':
    case 'hsla':
      final (values, alpha) = _readArguments(inner, name);
      return _hslToRgb(
        _hue(values[0]),
        _percentage(values[1]),
        _percentage(values[2]),
        _alpha(alpha),
      );
  }
  throw span.error(
    'The color function "$name()" is not supported. '
    '$_supportedColors',
  );
}

/// Splits the inside of `rgb()` or `hsl()` into its three values and its
/// optional alpha. Accepts both `rgb(1, 2, 3, 0.5)` and `rgb(1 2 3 / 0.5)`.
(List<CssSpan>, CssSpan?) _readArguments(CssSpan inner, String name) {
  final commaParts = inner.splitAt(',');
  List<CssSpan> parts;
  CssSpan? alpha;
  if (commaParts.length > 1) {
    parts = commaParts;
    if (parts.length == 4) {
      alpha = parts.removeLast();
    }
  } else {
    final slashParts = inner.splitAt('/');
    if (slashParts.length > 2) {
      throw slashParts[2].error('"$name()" can only have one "/".');
    }
    parts = slashParts[0].splitWords();
    if (slashParts.length == 2) {
      alpha = slashParts[1];
    }
  }
  if (parts.length != 3 || parts.any((part) => part.isEmpty)) {
    throw inner.error(
      '"$name()" needs three values and an optional alpha, such as '
      '"$name(255, 136, 0)" or "$name(255 136 0 / 50%)".',
    );
  }
  return (parts, alpha);
}

CssNumber _number(CssSpan span) {
  if (span.text.toLowerCase() == 'none') {
    return const CssNumber(0, '');
  }
  final number = CssNumber.tryParse(span.text);
  if (number == null) {
    throw span.error(
      'Expected a number, but found "${span.text}".',
    );
  }
  return number;
}

double _rgbChannel(CssSpan span) {
  final number = _number(span);
  switch (number.unit) {
    case '':
      return number.value.clamp(0.0, 255.0);
    case '%':
      return (number.value * 2.55).clamp(0.0, 255.0);
  }
  throw span.error(
    'A red, green or blue value is a number from 0 to 255 or '
    'a percentage, but found "${span.text}".',
  );
}

double _alpha(CssSpan? span) {
  if (span == null) {
    return 1;
  }
  final number = _number(span);
  switch (number.unit) {
    case '':
      return number.value.clamp(0.0, 1.0);
    case '%':
      return (number.value / 100).clamp(0.0, 1.0);
  }
  throw span.error(
    'An alpha value is a number from 0 to 1 or a percentage, '
    'but found "${span.text}".',
  );
}

double _hue(CssSpan span) {
  final number = _number(span);
  if (number.unit.isEmpty) {
    return number.value;
  }
  final degrees = angleToDegrees(number.value, number.unit);
  if (degrees == null) {
    throw span.error(
      'A hue is a number or an angle, such as 120 or 120deg, '
      'but found "${span.text}".',
    );
  }
  return degrees;
}

double _percentage(CssSpan span) {
  final number = _number(span);
  if (number.unit == '%' || number.unit.isEmpty) {
    return number.value.clamp(0.0, 100.0);
  }
  throw span.error(
    'Expected a percentage, such as 50%, but found '
    '"${span.text}".',
  );
}

/// Converts HSL to RGB, as in the CSS Color specification.
RgbaColor _hslToRgb(
  double hue,
  double saturation,
  double lightness,
  double alpha,
) {
  var h = hue % 360;
  if (h < 0) {
    h += 360;
  }
  final s = saturation / 100;
  final l = lightness / 100;
  double channel(int n) {
    final k = (n + h / 30) % 12;
    final a = s * math.min(l, 1 - l);
    final m = math.max(-1.0, math.min(math.min(k - 3, 9 - k), 1.0));
    return (l - a * m) * 255;
  }

  return RgbaColor(channel(0), channel(8), channel(4), alpha);
}
