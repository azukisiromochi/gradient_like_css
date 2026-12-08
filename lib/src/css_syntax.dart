/// Small helpers for reading CSS text. They keep track of where each piece
/// came from, so that a [FormatException] can point at the exact place.
library;

import 'dart:math' as math;

/// The text the user passed, with CSS comments blanked out for reading.
class CssSource {
  /// Creates a source for [original].
  CssSource(this.original) : _text = _blankComments(original);

  /// The text exactly as the user passed it. Errors point into this text.
  final String original;

  /// The same text with each `/* ... */` comment replaced by spaces, so that
  /// every character keeps its index.
  final String _text;

  /// The whole text.
  CssSpan get all => CssSpan._(this, 0, _text.length);

  static String _blankComments(String text) {
    final buffer = StringBuffer();
    var index = 0;
    while (index < text.length) {
      final open = text.indexOf('/*', index);
      if (open < 0) {
        buffer.write(text.substring(index));
        break;
      }
      final close = text.indexOf('*/', open + 2);
      final end = close < 0 ? text.length : close + 2;
      buffer
        ..write(text.substring(index, open))
        ..write(' ' * (end - open));
      index = end;
    }
    return buffer.toString();
  }
}

/// A part of a [CssSource], from [start] (inclusive) to [end] (exclusive).
class CssSpan {
  CssSpan._(this.source, this.start, this.end);

  /// The source this span belongs to.
  final CssSource source;

  /// The index of the first character.
  final int start;

  /// The index just after the last character.
  final int end;

  /// The text of this span, with comments blanked out.
  String get text => source._text.substring(start, end);

  /// Whether this span has no characters.
  bool get isEmpty => end <= start;

  /// The part of this span from [from] to [to], counted from [start].
  CssSpan sub(int from, [int? to]) =>
      CssSpan._(source, start + from, to == null ? end : start + to);

  /// This span without whitespace at either end.
  CssSpan trim() {
    var newStart = start;
    var newEnd = end;
    while (newStart < newEnd && _isSpace(source._text, newStart)) {
      newStart++;
    }
    while (newEnd > newStart && _isSpace(source._text, newEnd - 1)) {
      newEnd--;
    }
    return CssSpan._(source, newStart, newEnd);
  }

  /// A [FormatException] that points at the start of this span.
  FormatException error(String message) =>
      FormatException(message, source.original, start);

  /// Returns the index of the `)` that closes the `(` at [openIndex], or
  /// throws if there is none inside this span.
  int closingParenthesis(int openIndex) {
    var depth = 0;
    for (var i = openIndex; i < end; i++) {
      final char = source._text[i];
      if (char == '(') {
        depth++;
      } else if (char == ')') {
        depth--;
        if (depth == 0) {
          return i;
        }
      }
    }
    throw FormatException(
      'This "(" is never closed. Add a ")".',
      source.original,
      openIndex,
    );
  }

  /// Splits this span at each [separator] character that isn't inside
  /// parentheses. Each part is trimmed.
  List<CssSpan> splitAt(String separator) {
    final parts = <CssSpan>[];
    var depth = 0;
    var partStart = start;
    for (var i = start; i < end; i++) {
      final char = source._text[i];
      if (char == '(') {
        depth++;
      } else if (char == ')') {
        depth--;
        if (depth < 0) {
          throw FormatException(
            'This ")" has no matching "(".',
            source.original,
            i,
          );
        }
      } else if (char == separator && depth == 0) {
        parts.add(CssSpan._(source, partStart, i).trim());
        partStart = i + 1;
      }
    }
    if (depth > 0) {
      final open = source._text.lastIndexOf('(', end - 1);
      throw FormatException(
        'This "(" is never closed. Add a ")".',
        source.original,
        open,
      );
    }
    parts.add(CssSpan._(source, partStart, end).trim());
    return parts;
  }

  /// Splits this span at whitespace that isn't inside parentheses.
  List<CssSpan> splitWords() {
    final words = <CssSpan>[];
    var depth = 0;
    int? wordStart;
    for (var i = start; i < end; i++) {
      final char = source._text[i];
      if (char == '(') {
        depth++;
      } else if (char == ')') {
        depth--;
      }
      final isSpace = depth == 0 && _isSpace(source._text, i);
      if (isSpace) {
        if (wordStart != null) {
          words.add(CssSpan._(source, wordStart, i));
          wordStart = null;
        }
      } else {
        wordStart ??= i;
      }
    }
    if (wordStart != null) {
      words.add(CssSpan._(source, wordStart, end));
    }
    return words;
  }
}

bool _isSpace(String text, int index) {
  // Space, tab, line feed, form feed and carriage return.
  return const {0x20, 0x09, 0x0A, 0x0C, 0x0D}.contains(text.codeUnitAt(index));
}

final _numberPattern = RegExp(
  r'^([+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:[eE][+-]?\d+)?)(%|[a-zA-Z]+)?$',
);

/// A CSS number with an optional unit, such as `45deg`, `40%` or `0.5`.
class CssNumber {
  /// Creates a number.
  const CssNumber(this.value, this.unit);

  /// Reads [text] as a number, or returns `null` if it isn't one.
  static CssNumber? tryParse(String text) {
    final match = _numberPattern.firstMatch(text);
    if (match == null) {
      return null;
    }
    return CssNumber(
      double.parse(match.group(1)!),
      (match.group(2) ?? '').toLowerCase(),
    );
  }

  /// The number.
  final double value;

  /// The unit in lowercase, such as `'deg'` or `'%'`, or `''` for none.
  final String unit;
}

/// Converts an angle to degrees. Returns `null` if [unit] isn't an angle
/// unit.
double? angleToDegrees(double value, String unit) {
  switch (unit) {
    case 'deg':
      return value;
    case 'grad':
      return value * 0.9;
    case 'rad':
      return value * 180 / math.pi;
    case 'turn':
      return value * 360;
  }
  return null;
}
