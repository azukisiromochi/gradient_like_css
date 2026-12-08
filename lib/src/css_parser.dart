import 'css_color.dart';
import 'css_syntax.dart';
import 'gradient_spec.dart';
import 'radial_spec.dart';

/// The kinds of CSS gradient, and the functions of this package that read
/// them.
enum GradientKind {
  /// `linear-gradient()`.
  linear('45deg, red, blue', 'linearGradient', 'repeatingLinearGradient'),

  /// `radial-gradient()`.
  radial('circle, red, blue', 'radialGradient', 'repeatingRadialGradient');

  const GradientKind(this.example, this.function, this.repeatingFunction);

  /// A short example of the arguments.
  final String example;

  /// The Dart function that reads this kind.
  final String function;

  /// The Dart function that reads the repeating form of this kind.
  final String repeatingFunction;

  /// The CSS function, such as `linear-gradient`.
  String get css => '$name-gradient';
}

/// Reads a CSS linear gradient, such as
/// `linear-gradient(45deg, red, blue)` or just `45deg, red, blue`.
///
/// Also accepts a whole declaration, such as
/// `background: linear-gradient(45deg, red, blue);`, and
/// `repeating-linear-gradient(...)`. When [repeating] is true, the text must
/// not be a `linear-gradient(...)`, and the result always repeats.
///
/// Throws a [FormatException] that points at the problem.
GradientSpec parseLinearGradient(String input, {bool repeating = false}) {
  final (span, isRepeating) = _readFunction(
    input,
    GradientKind.linear,
    repeating: repeating,
  );
  final arguments = _splitArguments(span);
  final direction = _parseDirection(arguments.first);
  final items = _parseItems(arguments.skip(direction == null ? 0 : 1), span);
  return GradientSpec(
    direction: direction ?? const AngleDirection(180),
    items: items,
    repeating: isRepeating,
  );
}

/// Reads a CSS radial gradient, such as
/// `radial-gradient(circle at top, red, blue)` or just
/// `circle at top, red, blue`.
///
/// Accepts the same forms as [parseLinearGradient], with
/// `repeating-radial-gradient(...)` for a repeating gradient.
///
/// Throws a [FormatException] that points at the problem.
RadialGradientSpec parseRadialGradient(
  String input, {
  bool repeating = false,
}) {
  final (span, isRepeating) = _readFunction(
    input,
    GradientKind.radial,
    repeating: repeating,
  );
  final arguments = _splitArguments(span);
  final first = arguments.first;
  final hasShape = _isRadialShape(first);
  final items = _parseItems(arguments.skip(hasShape ? 1 : 0), span);
  if (!hasShape) {
    return RadialGradientSpec(
      circle: false,
      extent: RadialExtent.farthestCorner,
      items: items,
      repeating: isRepeating,
    );
  }

  final words = first.splitWords();
  final at = words.indexWhere((word) => word.text.toLowerCase() == 'at');
  final shapeWords = at < 0 ? words : words.sublist(0, at);
  var center = BoxPosition.center;
  if (at >= 0) {
    center = _parseBoxPosition(words[at], words.sublist(at + 1));
  }

  bool? circle;
  RadialExtent? extent;
  final radii = <StopPosition>[];
  for (var i = 0; i < shapeWords.length; i++) {
    final word = shapeWords[i];
    final lower = word.text.toLowerCase();
    final keyword = _radialExtents[lower];
    if (lower == 'circle' || lower == 'ellipse') {
      if (circle != null) {
        throw word.error('The shape is given twice.');
      }
      circle = lower == 'circle';
    } else if (keyword != null) {
      if (extent != null || radii.isNotEmpty) {
        throw word.error('The size is given twice.');
      }
      extent = keyword;
    } else if (CssNumber.tryParse(word.text) != null) {
      final previous = i > 0 ? shapeWords[i - 1].text : '';
      final follows = CssNumber.tryParse(previous) != null;
      if (extent != null || (radii.isNotEmpty && !follows)) {
        throw word.error('The size is given twice.');
      }
      if (radii.length == 2) {
        throw word.error(
          'Too many sizes. Give one length for a circle, such as "circle '
          '50px", or two for an ellipse, such as "ellipse 50px 30px".',
        );
      }
      final radius = _parsePosition(word, what: 'a size');
      if (radius.value < 0) {
        throw word.error("A size can't be negative.");
      }
      radii.add(radius);
    } else {
      throw word.error(
        'Unexpected "${word.text}". A radial gradient starts with its shape '
        '(circle or ellipse), its size and "at" its center, such as '
        '"circle 50px at top left", before the first color.',
      );
    }
  }

  if (radii.length == 1) {
    if (circle == false) {
      throw first.error(
        'An ellipse needs two sizes, such as "ellipse 50px 30px". Write '
        '"circle" for one size.',
      );
    }
    if (radii.first.isPercent) {
      throw first.error(
        "A circle's size must be a length, such as 50px, not a percentage. "
        'Use "ellipse" with two sizes for percentages.',
      );
    }
    circle = true;
  } else if (radii.length == 2) {
    if (circle == true) {
      throw first.error(
        'A circle takes one size, such as "circle 50px". Write "ellipse" for '
        'two sizes.',
      );
    }
    circle = false;
  }
  return RadialGradientSpec(
    circle: circle ?? false,
    extent: radii.isEmpty ? extent ?? RadialExtent.farthestCorner : null,
    radii: radii,
    center: center,
    items: items,
    repeating: isRepeating,
  );
}

const _radialExtents = {
  'closest-side': RadialExtent.closestSide,
  'closest-corner': RadialExtent.closestCorner,
  'farthest-side': RadialExtent.farthestSide,
  'farthest-corner': RadialExtent.farthestCorner,
};

/// Whether [argument], the first argument of a radial gradient, gives its
/// shape, size or center instead of being the first color stop.
bool _isRadialShape(CssSpan argument) {
  final words = argument.splitWords();
  const keywords = {'circle', 'ellipse', 'at'};
  for (final word in words) {
    final lower = word.text.toLowerCase();
    if (keywords.contains(lower) || _radialExtents.containsKey(lower)) {
      return true;
    }
  }
  // Only a size, such as "50px".
  return words.every((word) => CssNumber.tryParse(word.text) != null);
}

/// Reads a CSS `<position>`, such as `center`, `30% 40%` or
/// `right 10px top`. [at] is the word "at" before it, for errors.
BoxPosition _parseBoxPosition(CssSpan at, List<CssSpan> words) {
  if (words.isEmpty) {
    throw at.error(
      'Expected a position after "at", such as "at center" or "at 30% 40%".',
    );
  }
  if (words.length > 4) {
    throw words[4].error(
      'Too many values. A position has up to four values, such as '
      '"right 10px top 20px".',
    );
  }
  final keywords = [for (final word in words) _positionKeyword(word)];

  if (words.length <= 2) {
    final offsets = [
      for (var i = 0; i < words.length; i++)
        keywords[i]?.offset ?? BoxOffset(_parsePosition(words[i])),
    ];
    if (words.length == 1) {
      if (keywords.first?.vertical == true) {
        return BoxPosition(BoxOffset.center, offsets.first);
      }
      return BoxPosition(offsets.first, BoxOffset.center);
    }
    final (first, second) = (keywords[0], keywords[1]);
    final xFirst = first?.vertical != true && second?.horizontal != true;
    if (xFirst) {
      return BoxPosition(offsets[0], offsets[1]);
    }
    // Two keywords can come in either order, such as "top left".
    final swapped = first != null &&
        second != null &&
        first.horizontal != true &&
        second.vertical != true;
    if (swapped) {
      return BoxPosition(offsets[1], offsets[0]);
    }
    throw words[0].error(
      'Expected the position across, then down, such as "left 20%" or '
      '"30% top". Only two keywords can come in the other order.',
    );
  }

  // Three or four values: keywords, each with an optional offset, such as
  // "right 10px top" or "left 10px bottom 20%".
  BoxOffset? x;
  BoxOffset? y;
  var i = 0;
  while (i < words.length) {
    final keyword = keywords[i];
    if (keyword == null) {
      throw words[i].error(
        'Expected top, bottom, left, right or center, such as in "right '
        '10px top 20px", but found "${words[i].text}".',
      );
    }
    var offset = keyword.offset;
    i++;
    if (i < words.length && keywords[i] == null) {
      if (keyword.name == 'center') {
        throw words[i].error("The keyword center can't have an offset.");
      }
      final distance = _parsePosition(words[i]);
      offset = BoxOffset(distance, fromEnd: keyword.fromEnd);
      i++;
    }
    final horizontal = keyword.horizontal ?? x == null;
    if (horizontal ? x != null : y != null) {
      throw words[i - 1].error(
        'The position gives the same direction twice. Give one of left, '
        'center and right, and one of top, center and bottom.',
      );
    }
    if (horizontal) {
      x = offset;
    } else {
      y = offset;
    }
  }
  if (x == null || y == null) {
    throw words.first.error(
      'Expected a position across and down, such as "right 10px top 20px".',
    );
  }
  return BoxPosition(x, y);
}

/// A keyword in a CSS `<position>`.
class _PositionKeyword {
  const _PositionKeyword(this.name, this.percent, this.horizontal);

  /// The keyword, such as `left`.
  final String name;

  /// Where the keyword alone puts the center, such as 0 for left.
  final double percent;

  /// `true` for left and right, `false` for top and bottom and `null` for
  /// center, which can be either.
  final bool? horizontal;

  /// `true` for top and bottom, `false` for left and right and `null` for
  /// center.
  bool? get vertical => horizontal == null ? null : !horizontal!;

  /// Whether an offset after the keyword counts from the right or bottom.
  bool get fromEnd => percent == 100;

  BoxOffset get offset => BoxOffset(StopPosition.percent(percent));
}

const _positionKeywords = {
  'left': _PositionKeyword('left', 0, true),
  'right': _PositionKeyword('right', 100, true),
  'top': _PositionKeyword('top', 0, false),
  'bottom': _PositionKeyword('bottom', 100, false),
  'center': _PositionKeyword('center', 50, null),
};

_PositionKeyword? _positionKeyword(CssSpan word) =>
    _positionKeywords[word.text.toLowerCase()];

/// Reads the text of a gradient, and returns the part with its arguments,
/// and whether it repeats. Strips a declaration such as `background: ...;`
/// and the function name, such as `linear-gradient(...)`.
(CssSpan, bool) _readFunction(
  String input,
  GradientKind kind, {
  required bool repeating,
}) {
  final source = CssSource(input);
  var span = _stripDeclaration(source.all.trim());
  if (span.isEmpty) {
    throw span.error(
      'Expected a CSS gradient, such as "${kind.example}", but the text is '
      'empty.',
    );
  }

  var isRepeating = repeating;
  final function = RegExp(r'^([a-zA-Z-]+)\(').firstMatch(span.text);
  final name = function?.group(1)!.toLowerCase();
  if (function != null && name!.endsWith('gradient')) {
    final open = span.start + function.group(1)!.length;
    final close = span.closingParenthesis(open);
    if (close != span.end - 1) {
      final rest = span.sub(close + 1 - span.start).trim();
      throw rest.error(
        'Unexpected text after the gradient. Only one gradient is '
        'supported, with nothing after it.',
      );
    }
    if (name == kind.css) {
      if (repeating) {
        throw span.error(
          'This is a ${kind.css}(). Use ${kind.function}() for it, or '
          'write repeating-${kind.css}().',
        );
      }
    } else if (name == 'repeating-${kind.css}') {
      isRepeating = true;
    } else {
      throw span.error(_otherFunction(name, kind));
    }
    span = span.sub(open + 1 - span.start, close - span.start).trim();
  } else {
    final gradient = span.text.toLowerCase().indexOf('gradient(');
    if (gradient >= 0) {
      throw span.error(
        'Unexpected text before the gradient. Pass only the gradient, with '
        'nothing before it.',
      );
    }
  }
  return (span, isRepeating);
}

/// The error for a gradient function [name] that isn't one of [kind].
String _otherFunction(String name, GradientKind kind) {
  if (name.startsWith('-')) {
    return 'Vendor-prefixed gradients such as "$name()" use an older syntax '
        'with different angles. Use the standard ${kind.css}() instead.';
  }
  for (final other in GradientKind.values) {
    if (name == other.css) {
      return 'This is a $name(). Use ${other.function}() for it.';
    }
    if (name == 'repeating-${other.css}') {
      return 'This is a $name(). Use ${other.repeatingFunction}() for it.';
    }
  }
  if (name == 'conic-gradient' || name == 'repeating-conic-gradient') {
    return '"$name()" is not supported yet.';
  }
  return 'Unknown gradient "$name()". Use ${kind.css}() or '
      'repeating-${kind.css}().';
}

/// Removes a property name, a trailing `;` and `!important`, so that a
/// pasted `background: linear-gradient(...);` works.
CssSpan _stripDeclaration(CssSpan span) {
  var result = span;
  final property = RegExp(r'^[a-zA-Z-]+\s*:').firstMatch(result.text);
  if (property != null) {
    result = result.sub(property.end).trim();
  }
  while (result.text.endsWith(';')) {
    result = result.sub(0, result.text.length - 1).trim();
  }
  final important = RegExp(r'!\s*important$', caseSensitive: false);
  final match = important.firstMatch(result.text);
  if (match != null) {
    result = result.sub(0, match.start).trim();
  }
  return result;
}

List<CssSpan> _splitArguments(CssSpan span) {
  final arguments = span.splitAt(',');
  for (final argument in arguments) {
    if (argument.isEmpty) {
      throw argument.error('Expected a value here, but found nothing.');
    }
  }
  return arguments;
}

/// Reads an angle or `to <side-or-corner>`. Returns `null` if [argument] is
/// neither, which means it is the first color stop.
GradientDirection? _parseDirection(CssSpan argument) {
  final words = argument.splitWords();
  if (words.first.text.toLowerCase() == 'to') {
    return _parseSideOrCorner(argument, words);
  }
  if (words.length != 1) {
    return null;
  }
  final number = CssNumber.tryParse(words.first.text);
  if (number == null) {
    return null;
  }
  final degrees = angleToDegrees(number.value, number.unit);
  if (degrees != null) {
    return AngleDirection(degrees);
  }
  if (number.unit.isEmpty) {
    if (number.value == 0) {
      return const AngleDirection(0);
    }
    throw argument.error(
      'An angle needs a unit, such as "${argument.text}deg". The units are '
      'deg, rad, grad and turn.',
    );
  }
  throw argument.error(
    'A gradient starts with an angle, "to <side>" or a color, but found '
    '"${argument.text}".',
  );
}

GradientDirection _parseSideOrCorner(
  CssSpan argument,
  List<CssSpan> words,
) {
  if (words.length < 2 || words.length > 3) {
    throw argument.error(
      'Expected "to" and one or two sides, such as "to right" or '
      '"to top left".',
    );
  }
  var x = 0;
  var y = 0;
  for (final word in words.skip(1)) {
    switch (word.text.toLowerCase()) {
      case 'left' when x == 0:
        x = -1;
      case 'right' when x == 0:
        x = 1;
      case 'top' when y == 0:
        y = -1;
      case 'bottom' when y == 0:
        y = 1;
      default:
        throw word.error(
          'Unexpected "${word.text}". After "to", write one or two of top, '
          'bottom, left and right, such as "to top left".',
        );
    }
  }
  return SideOrCornerDirection(x, y);
}

/// Reads the color stops and hints in [arguments], and checks them.
List<GradientItem> _parseItems(Iterable<CssSpan> arguments, CssSpan span) {
  final items = [
    for (final argument in arguments) parseColorStopOrHint(argument),
  ];
  checkItems(items, span);
  return items;
}

/// Reads a color stop, such as `red 40%`, or a color hint, such as `40%`.
GradientItem parseColorStopOrHint(CssSpan argument) {
  final words = argument.splitWords();
  if (words.length == 1 && CssNumber.tryParse(words.first.text) != null) {
    return ColorHint(_parsePosition(words.first));
  }
  if (words.length > 3) {
    throw words[3].error(
      'Too many values. A color stop is a color and up to two positions, '
      'such as "red 40% 60%".',
    );
  }
  final color = parseColor(words.first);
  final positions = [
    for (final word in words.skip(1)) _parsePosition(word),
  ];
  return ColorStop(color, positions);
}

/// Checks the rules for the color stop list: at least one color stop, and
/// each color hint between two color stops.
void checkItems(List<GradientItem> items, CssSpan span) {
  if (!items.any((item) => item is ColorStop)) {
    throw span.error('A gradient needs at least one color.');
  }
  for (var i = 0; i < items.length; i++) {
    if (items[i] is! ColorHint) {
      continue;
    }
    final isFirst = i == 0;
    final isLast = i == items.length - 1;
    if (isFirst || isLast || items[i + 1] is ColorHint) {
      throw span.error(
        'A color hint, a position without a color, must be between two '
        'colors, such as the 30% in "red, 30%, blue".',
      );
    }
  }
}

StopPosition _parsePosition(CssSpan word, {String what = 'a position'}) {
  final text = word.text;
  if (text.toLowerCase().startsWith('calc(')) {
    throw word.error('calc() is not supported. Use a % or px value.');
  }
  final number = CssNumber.tryParse(text);
  if (number == null) {
    throw word.error(
      'Expected $what, such as 40% or 20px, but found "$text".',
    );
  }
  final value = number.value;
  switch (number.unit) {
    case '%':
      return StopPosition.percent(value);
    case 'px':
      return StopPosition.pixels(value);
    case '' when value == 0:
      return const StopPosition.pixels(0);
    case '':
      throw word.error(
        'A position needs a unit, such as "$text%" or "${text}px".',
      );
    // Absolute units have a fixed size in CSS pixels.
    case 'in':
      return StopPosition.pixels(value * 96);
    case 'cm':
      return StopPosition.pixels(value * 96 / 2.54);
    case 'mm':
      return StopPosition.pixels(value * 96 / 25.4);
    case 'q':
      return StopPosition.pixels(value * 96 / 101.6);
    case 'pt':
      return StopPosition.pixels(value * 96 / 72);
    case 'pc':
      return StopPosition.pixels(value * 16);
  }
  throw word.error(
    'The unit "${number.unit}" is not supported, because its size depends '
    'on the page. Use % or px.',
  );
}
