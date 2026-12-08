import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'css_linear_gradient.dart';
import 'css_parser.dart';
import 'css_syntax.dart';
import 'gradient_spec.dart';
import 'lru_cache.dart';

/// Creates a [LinearGradient] from a CSS `linear-gradient()`.
///
/// Paste the CSS as it is:
///
/// ```dart
/// BoxDecoration(
///   gradient: linearGradient(
///     'linear-gradient(162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%)',
///   ),
/// );
/// ```
///
/// [css] can be:
///
/// * the arguments alone, such as `'45deg, red, blue'`,
/// * the whole function, such as `'linear-gradient(45deg, red, blue)'`,
/// * a whole declaration, such as
///   `'background: linear-gradient(45deg, red, blue);'`, or
/// * a `repeating-linear-gradient(...)`, which returns a repeating gradient.
///
/// It supports what CSS Images Level 3 supports for linear gradients:
///
/// * an angle in `deg`, `rad`, `grad` or `turn`, or `to <side-or-corner>`,
///   such as `to top right`. Without one, the gradient runs from top to
///   bottom.
/// * colors as names (such as `orange`), `transparent`, hex codes (`#f80`,
///   `#f80c`, `#ff8800`, `#ff8800cc`), `rgb()`, `rgba()`, `hsl()` and
///   `hsla()`.
/// * up to two positions for each color, in `%` or `px`. Other absolute
///   units, such as `pt` and `cm`, also work.
/// * color hints, such as the `30%` in `red, 30%, blue`.
///
/// The result paints exactly as a browser does, on a box of any size. See
/// [CssLinearGradient].
///
/// If [css] can't be read, this throws a [FormatException] whose message
/// says what is wrong and where.
///
/// ### The list form (deprecated)
///
/// The 1.x form still works in 2.x:
///
/// ```dart
/// linearGradient(135, ['orange', 'orange 60%', 'cyan']);
/// ```
///
/// Here [css] is an angle in degrees, an [Alignment] for the end of the
/// gradient (like `to <side-or-corner>`), or `null` for top to bottom, and
/// [colorStopList] holds the color stops. In debug builds, the first call
/// prints a warning once. This form will be removed in 3.0.0.
///
/// The same text always gives an equal gradient, and the result is cached,
/// so calling this in a `build` method is cheap. Keeping the gradient in a
/// `final` or `static` field is cheaper still.
CssLinearGradient linearGradient(
  Object? css, [
  List<String>? colorStopList,
]) {
  if (colorStopList != null) {
    return _legacyLinearGradient(css, colorStopList);
  }
  if (css is String) {
    return cachedGradient(
      (GradientKind.linear, css, false),
      () => createCssLinearGradient(parseLinearGradient(css)),
    );
  }
  throw const FormatException(
    'Pass a CSS gradient as a string, such as '
    "linearGradient('45deg, red, blue'). The older form also needs a list "
    "of color stops, such as linearGradient(45, ['red', 'blue']).",
  );
}

/// Creates a gradient that repeats, from a CSS
/// `repeating-linear-gradient()`.
///
/// ```dart
/// BoxDecoration(
///   gradient: repeatingLinearGradient(
///     '45deg, white, white 10px, silver 10px, silver 20px',
///   ),
/// );
/// ```
///
/// [css] can be the arguments alone, the whole
/// `repeating-linear-gradient(...)` function or a whole declaration, and
/// supports the same values as [linearGradient]. The part between the first
/// and the last color stop repeats in both directions.
///
/// If [css] can't be read, this throws a [FormatException].
CssLinearGradient repeatingLinearGradient(String css) {
  return cachedGradient(
    (GradientKind.linear, css, true),
    () => createCssLinearGradient(parseLinearGradient(css, repeating: true)),
  );
}

/// Parsed gradients, so that the same text is only read once. The key is
/// the kind of gradient, the text and whether it repeats, or, for the list
/// form, its arguments.
final _cache = LruCache<Object, Gradient>(256);

/// Returns the gradient for [key] from the cache, making it with [create]
/// if it isn't there. This is for the package's own use and isn't
/// exported.
T cachedGradient<T extends Gradient>(Object key, T Function() create) {
  return _cache.putIfAbsent(key, create) as T;
}

/// The cache of parsed gradients. This is for tests and isn't exported.
@visibleForTesting
LruCache<Object, Gradient> get debugGradientCache => _cache;

var _warnedAboutListForm = false;

CssLinearGradient _legacyLinearGradient(
  Object? angleOrEndAlignment,
  List<String> colorStopList,
) {
  assert(() {
    if (!_warnedAboutListForm) {
      _warnedAboutListForm = true;
      debugPrint(
        'gradient_like_css: linearGradient(angle, [colorStops]) is '
        'deprecated and will be removed in 3.0.0. Pass a CSS string '
        "instead, such as linearGradient('135deg, orange, orange 60%, "
        "cyan'). See "
        'https://github.com/azukisiromochi/gradient_like_css#migrating-from-1x',
      );
    }
    return true;
  }());

  if (angleOrEndAlignment is String) {
    throw const FormatException(
      'When the first argument is a CSS string, leave out the second '
      'argument.',
    );
  }
  final key = (angleOrEndAlignment, colorStopList.join('\n'));
  return cachedGradient(key, () {
    final direction = _legacyDirection(angleOrEndAlignment);
    final items = <GradientItem>[];
    for (final entry in colorStopList) {
      final span = CssSource(entry).all.trim();
      if (span.isEmpty) {
        throw span.error('A color stop is empty.');
      }
      items.add(parseColorStopOrHint(span));
    }
    checkItems(items, CssSource(colorStopList.join(', ')).all);
    return createCssLinearGradient(
      GradientSpec(direction: direction, items: items),
    );
  });
}

GradientDirection _legacyDirection(Object? angleOrEndAlignment) {
  if (angleOrEndAlignment == null) {
    return const AngleDirection(180);
  }
  if (angleOrEndAlignment is num) {
    return AngleDirection(angleOrEndAlignment.toDouble());
  }
  if (angleOrEndAlignment is Alignment) {
    final x = angleOrEndAlignment.x;
    final y = angleOrEndAlignment.y;
    const units = [-1.0, 0.0, 1.0];
    if (units.contains(x) && units.contains(y) && (x != 0 || y != 0)) {
      // Alignment.centerRight is "to right", Alignment.topLeft is
      // "to top left", and so on.
      return SideOrCornerDirection(x.toInt(), y.toInt());
    }
    return AlignmentDirection(angleOrEndAlignment);
  }
  throw const FormatException(
    'The first argument must be a CSS string. In the older list form, it '
    'must be a num, an Alignment or null.',
  );
}
