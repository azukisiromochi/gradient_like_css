import 'css_color.dart';
import 'css_syntax.dart';
import 'gradient_spec.dart';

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
  final source = CssSource(input);
  var span = _stripDeclaration(source.all.trim());
  if (span.isEmpty) {
    throw span.error(
      'Expected a CSS gradient, such as "45deg, red, blue", but the text is '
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
    switch (name) {
      case 'linear-gradient':
        if (repeating) {
          throw span.error(
            'This is a linear-gradient(). Use linearGradient() for it, or '
            'write repeating-linear-gradient().',
          );
        }
      case 'repeating-linear-gradient':
        isRepeating = true;
      default:
        throw span.error(_unsupportedFunction(name));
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

  final arguments = _splitArguments(span);
  final direction = _parseDirection(arguments.first);
  final items = <GradientItem>[];
  for (final argument in arguments.skip(direction == null ? 0 : 1)) {
    items.add(parseColorStopOrHint(argument));
  }
  checkItems(items, span);
  return GradientSpec(
    direction: direction ?? const AngleDirection(180),
    items: items,
    repeating: isRepeating,
  );
}

String _unsupportedFunction(String name) {
  if (name.startsWith('-')) {
    return 'Vendor-prefixed gradients such as "$name()" use an older syntax '
        'with different angles. Use the standard linear-gradient() instead.';
  }
  const later = [
    'radial-gradient',
    'repeating-radial-gradient',
    'conic-gradient',
    'repeating-conic-gradient',
  ];
  if (later.contains(name)) {
    return '"$name()" is not supported yet. Only linear-gradient() and '
        'repeating-linear-gradient() are.';
  }
  return 'Unknown gradient "$name()". Use linear-gradient() or '
      'repeating-linear-gradient().';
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

StopPosition _parsePosition(CssSpan word) {
  final text = word.text;
  if (text.toLowerCase().startsWith('calc(')) {
    throw word.error('calc() is not supported. Use a % or px value.');
  }
  final number = CssNumber.tryParse(text);
  if (number == null) {
    throw word.error(
      'Expected a position, such as 40% or 20px, but found "$text".',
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
