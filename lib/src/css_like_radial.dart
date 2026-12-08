import 'css_like.dart';
import 'css_parser.dart';
import 'css_radial_gradient.dart';

/// Creates a [RadialGradient] from a CSS `radial-gradient()`.
///
/// Paste the CSS as it is:
///
/// ```dart
/// BoxDecoration(
///   gradient: radialGradient('circle at top left, #fff, #4a90e2'),
/// );
/// ```
///
/// [css] can be the arguments alone, the whole `radial-gradient(...)`
/// function or a whole declaration, like in [linearGradient]. A
/// `repeating-radial-gradient(...)` returns a repeating gradient.
///
/// It supports what CSS Images Level 3 supports for radial gradients:
///
/// * the shape, `circle` or `ellipse`. Without one, the shape is an
///   ellipse, unless the size is a single length.
/// * the size, as `closest-side`, `closest-corner`, `farthest-side` or
///   `farthest-corner`, as one length for a circle, such as `circle 50px`,
///   or as two lengths or percentages for an ellipse, such as
///   `ellipse 60% 40%`. Without one, the size is `farthest-corner`.
/// * the center, after `at`, such as `at top left`, `at 30% 40%` or
///   `at right 10px bottom 20px`. Without one, the center is the middle of
///   the box.
/// * the same colors, color stops and color hints as [linearGradient].
///   Positions are along a line from the center to the right, so `100%`
///   is the edge of the shape there.
///
/// The result paints exactly as a browser does, on a box of any size. See
/// [CssRadialGradient].
///
/// If [css] can't be read, this throws a [FormatException] whose message
/// says what is wrong and where.
///
/// Like [linearGradient], the result is cached, so calling this in a
/// `build` method is cheap.
CssRadialGradient radialGradient(String css) {
  return cachedGradient(
    (GradientKind.radial, css, false),
    () => createCssRadialGradient(parseRadialGradient(css)),
  );
}

/// Creates a gradient that repeats, from a CSS
/// `repeating-radial-gradient()`.
///
/// ```dart
/// BoxDecoration(
///   gradient: repeatingRadialGradient('circle, #fff 0 10px, #ddd 10px 20px'),
/// );
/// ```
///
/// [css] can be the arguments alone, the whole
/// `repeating-radial-gradient(...)` function or a whole declaration, and
/// supports the same values as [radialGradient]. The rings between the
/// first and the last color stop repeat all the way out.
///
/// If [css] can't be read, this throws a [FormatException].
CssRadialGradient repeatingRadialGradient(String css) {
  return cachedGradient(
    (GradientKind.radial, css, true),
    () => createCssRadialGradient(parseRadialGradient(css, repeating: true)),
  );
}
