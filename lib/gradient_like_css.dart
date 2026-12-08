/// Paste a CSS `linear-gradient()` into Flutter, and get a gradient that
/// looks exactly as it does in a browser.
///
/// ```dart
/// import 'package:gradient_like_css/gradient_like_css.dart';
///
/// BoxDecoration(
///   gradient: linearGradient('45deg, red, blue'),
/// );
/// ```
library;

export 'src/css_like.dart' show linearGradient, repeatingLinearGradient;
export 'src/css_linear_gradient.dart' show CssLinearGradient;
export 'src/web_colors.dart' show WebColors, X11Colors;
