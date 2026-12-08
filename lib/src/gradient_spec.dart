import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'css_color.dart';

/// Which way a gradient runs.
@immutable
sealed class GradientDirection {
  const GradientDirection();

  /// The gradient line for a box of [size]: its start and end points,
  /// measured from the center of the box.
  (Offset, Offset) line(Size size);

  /// Writes this direction the way CSS does, such as `45deg`.
  String toCss();
}

/// A CSS angle, such as `45deg`. `0deg` points up and angles grow clockwise.
class AngleDirection extends GradientDirection {
  /// Creates a direction from an angle in [degrees].
  const AngleDirection(this.degrees);

  /// The angle in degrees.
  final double degrees;

  @override
  (Offset, Offset) line(Size size) {
    final (sin, cos) = _sinCos(degrees);
    // CSS Images 3: the gradient line goes through the center of the box,
    // and is just long enough for the corners to get the first and last
    // colors.
    final length = (size.width * sin).abs() + (size.height * cos).abs();
    final end = Offset(sin, -cos) * (length / 2);
    return (-end, end);
  }

  @override
  String toCss() => '${formatNumber(degrees)}deg';

  @override
  bool operator ==(Object other) =>
      other is AngleDirection && other.degrees == degrees;

  @override
  int get hashCode => degrees.hashCode;
}

/// A CSS `to <side-or-corner>` direction, such as `to top right`.
class SideOrCornerDirection extends GradientDirection {
  /// Creates a direction toward a side or a corner. [x] is -1 for left, 1
  /// for right and 0 for neither. [y] is -1 for top, 1 for bottom and 0 for
  /// neither. They can't both be 0.
  const SideOrCornerDirection(this.x, this.y) : assert(x != 0 || y != 0);

  /// -1 for left, 1 for right, 0 for neither.
  final int x;

  /// -1 for top, 1 for bottom, 0 for neither.
  final int y;

  @override
  (Offset, Offset) line(Size size) {
    if (x == 0 || y == 0) {
      // A side is the same as an angle: to top is 0deg, to right is 90deg.
      final double degrees;
      if (y == -1) {
        degrees = 0;
      } else if (x == 1) {
        degrees = 90;
      } else if (y == 1) {
        degrees = 180;
      } else {
        degrees = 270;
      }
      return AngleDirection(degrees).line(size);
    }
    // For a corner, the gradient line points into that corner's quarter of
    // the box, at right angles to the line between the two neighboring
    // corners. So the angle depends on the shape of the box.
    var direction = Offset(x * size.height, y * size.width);
    if (direction.distance == 0) {
      direction = Offset(x.toDouble(), y.toDouble());
    }
    direction = direction / direction.distance;
    final length =
        (size.width * direction.dx).abs() + (size.height * direction.dy).abs();
    final end = direction * (length / 2);
    return (-end, end);
  }

  @override
  String toCss() {
    final words = [
      if (y == -1) 'top',
      if (y == 1) 'bottom',
      if (x == -1) 'left',
      if (x == 1) 'right',
    ];
    return 'to ${words.join(' ')}';
  }

  @override
  bool operator ==(Object other) =>
      other is SideOrCornerDirection && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

/// The 1.x way of passing any [Alignment] as the end of the gradient. The
/// gradient runs from the opposite point to [end]. CSS has no equivalent.
class AlignmentDirection extends GradientDirection {
  /// Creates a direction that ends at [end].
  const AlignmentDirection(this.end);

  /// Where the gradient ends.
  final Alignment end;

  @override
  (Offset, Offset) line(Size size) {
    final point = Offset(end.x * size.width / 2, end.y * size.height / 2);
    return (-point, point);
  }

  @override
  String toCss() => 'to $end';

  @override
  bool operator ==(Object other) =>
      other is AlignmentDirection && other.end == end;

  @override
  int get hashCode => end.hashCode;
}

/// Returns the sine and cosine of [degrees], exactly 0, 1 or -1 at multiples
/// of 90 degrees.
(double, double) _sinCos(double degrees) {
  var normalized = degrees % 360;
  if (normalized < 0) {
    normalized += 360;
  }
  if (normalized == 0) {
    return (0, 1);
  }
  if (normalized == 90) {
    return (1, 0);
  }
  if (normalized == 180) {
    return (0, -1);
  }
  if (normalized == 270) {
    return (-1, 0);
  }
  final radians = normalized * math.pi / 180;
  return (math.sin(radians), math.cos(radians));
}

/// The unit of a [StopPosition].
enum PositionUnit {
  /// A percentage of the gradient line, or of a full turn.
  percent('%'),

  /// Logical pixels.
  pixels('px'),

  /// Degrees, for conic gradients.
  degrees('deg');

  const PositionUnit(this.css);

  /// How CSS writes the unit.
  final String css;
}

/// A position on the gradient line, such as `40%`, `20px` or `90deg`.
@immutable
class StopPosition {
  /// A position as a percentage of the gradient line.
  const StopPosition.percent(this.value) : unit = PositionUnit.percent;

  /// A position in logical pixels from the start of the gradient line.
  const StopPosition.pixels(this.value) : unit = PositionUnit.pixels;

  /// An angle in degrees from the start of a conic gradient.
  const StopPosition.degrees(this.value) : unit = PositionUnit.degrees;

  /// The number, in percent, pixels or degrees.
  final double value;

  /// The unit of [value].
  final PositionUnit unit;

  /// Whether [value] is a percentage.
  bool get isPercent => unit == PositionUnit.percent;

  /// This position as a fraction of a gradient line [length] pixels long,
  /// or, for degrees, of a turn of [length] degrees.
  double toFraction(double length) {
    if (isPercent) {
      return value / 100;
    }
    return length == 0 ? 0 : value / length;
  }

  /// Writes this position the way CSS does, such as `40%`.
  String toCss() => '${formatNumber(value)}${unit.css}';

  @override
  bool operator ==(Object other) =>
      other is StopPosition && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);
}

/// An entry in a gradient's color stop list.
@immutable
sealed class GradientItem {
  const GradientItem();

  /// Writes this entry the way CSS does.
  String toCss();
}

/// A color stop, such as `red`, `red 40%` or `red 40% 60%`.
class ColorStop extends GradientItem {
  /// Creates a color stop with zero, one or two [positions].
  const ColorStop(this.color, [this.positions = const []]);

  /// The color.
  final RgbaColor color;

  /// Zero, one or two positions. Two positions make a band of solid color.
  final List<StopPosition> positions;

  @override
  String toCss() {
    final parts = [
      color.toCss(),
      for (final position in positions) position.toCss(),
    ];
    return parts.join(' ');
  }

  @override
  bool operator ==(Object other) =>
      other is ColorStop &&
      other.color == color &&
      listEquals(other.positions, positions);

  @override
  int get hashCode => Object.hash(color, Object.hashAll(positions));
}

/// A color hint, such as the `30%` in `red, 30%, blue`. It moves the point
/// where the two colors are mixed half and half.
class ColorHint extends GradientItem {
  /// Creates a color hint at [position].
  const ColorHint(this.position);

  /// Where the colors on either side are mixed half and half.
  final StopPosition position;

  @override
  String toCss() => position.toCss();

  @override
  bool operator ==(Object other) =>
      other is ColorHint && other.position == position;

  @override
  int get hashCode => position.hashCode;
}

/// Everything a CSS `linear-gradient()` says, before it is fitted to a box.
@immutable
class GradientSpec {
  /// Creates a gradient. [items] must hold at least one [ColorStop], must not
  /// start or end with a [ColorHint] and must not have two hints in a row.
  const GradientSpec({
    required this.direction,
    required this.items,
    this.repeating = false,
  });

  /// Which way the gradient runs.
  final GradientDirection direction;

  /// The color stops and color hints, in order.
  final List<GradientItem> items;

  /// Whether this is a `repeating-linear-gradient()`.
  final bool repeating;

  /// This gradient with every color's opacity multiplied by [factor].
  GradientSpec withAlphaScaled(double factor) {
    return GradientSpec(
      direction: direction,
      repeating: repeating,
      items: scaleItemsAlpha(items, factor),
    );
  }

  /// Works out the plain [LinearGradient] that paints this gradient exactly
  /// as CSS does on a box of [size].
  LinearGradient resolve(Size size) {
    final (start, end) = direction.line(size);
    final length = (end - start).distance;

    final (colors, stops) = resolveColorStops(items, length);

    double first;
    double last;
    TileMode tileMode;
    if (repeating) {
      first = stops.first;
      last = stops.last;
      tileMode = TileMode.repeated;
      if (last - first < 1e-9) {
        // The repeating part has no length. CSS paints the average color.
        final average = averageColor(items);
        return LinearGradient(
          colors: [average, average],
          stops: const [0, 1],
        );
      }
    } else {
      // Stops can lie before 0% or after 100%. Stretch the line to cover
      // them all, because Flutter only takes stops from 0 to 1.
      first = math.min(0, stops.first);
      last = math.max(1, stops.last);
      tileMode = TileMode.clamp;
    }

    Alignment alignmentAt(double fraction) {
      final point = Offset.lerp(start, end, fraction)!;
      return Alignment(
        size.width == 0 ? 0 : point.dx / (size.width / 2),
        size.height == 0 ? 0 : point.dy / (size.height / 2),
      );
    }

    final span = last - first;
    return LinearGradient(
      begin: alignmentAt(first),
      end: alignmentAt(last),
      colors: [for (final color in colors) color.toColor()],
      stops: [
        for (final stop in stops) ((stop - first) / span).clamp(0.0, 1.0),
      ],
      tileMode: tileMode,
    );
  }

  /// Writes this gradient the way CSS does.
  String toCss() {
    final name = repeating ? 'repeating-linear-gradient' : 'linear-gradient';
    final parts = [
      direction.toCss(),
      for (final item in items) item.toCss(),
    ];
    return '$name(${parts.join(', ')})';
  }

  @override
  bool operator ==(Object other) =>
      other is GradientSpec &&
      other.direction == direction &&
      other.repeating == repeating &&
      listEquals(other.items, items);

  @override
  int get hashCode => Object.hash(direction, repeating, Object.hashAll(items));
}

/// Fits the color stops and hints in [items] to a gradient line [length]
/// pixels long, or to a turn of [length] degrees, as in "color stop fixup"
/// in CSS Images 3. Turns hints and changes of opacity into extra stops, so
/// that Flutter blends the colors as CSS does.
///
/// Returns the colors and their positions as fractions of [length].
(List<RgbaColor>, List<double>) resolveColorStops(
  List<GradientItem> items,
  double length,
) {
  // One entry for each position. A stop with two positions becomes two
  // entries with the same color. A hint has no color.
  final colors = <RgbaColor?>[];
  final positions = <double?>[];
  for (final item in items) {
    switch (item) {
      case ColorStop(:final color, positions: final stopPositions):
        if (stopPositions.isEmpty) {
          colors.add(color);
          positions.add(null);
        }
        for (final position in stopPositions) {
          colors.add(color);
          positions.add(position.toFraction(length));
        }
      case ColorHint(:final position):
        colors.add(null);
        positions.add(position.toFraction(length));
    }
  }

  // 1. The first stop defaults to 0% and the last to 100%.
  positions[0] ??= 0;
  positions[positions.length - 1] ??= 1;

  // 2. A position before an earlier position moves up to it.
  var highest = double.negativeInfinity;
  for (var i = 0; i < positions.length; i++) {
    final position = positions[i];
    if (position != null) {
      highest = math.max(highest, position);
      positions[i] = highest;
    }
  }

  // 3. Stops without a position are spread evenly between the stops
  // around them.
  var i = 0;
  while (i < positions.length) {
    if (positions[i] != null) {
      i++;
      continue;
    }
    var before = i - 1;
    while (colors[before] == null) {
      before--;
    }
    var after = i;
    while (positions[after] == null || colors[after] == null) {
      after++;
    }
    final missing = [
      for (var j = before + 1; j < after; j++)
        if (colors[j] != null) j,
    ];
    final from = positions[before]!;
    final step = (positions[after]! - from) / (missing.length + 1);
    for (var k = 0; k < missing.length; k++) {
      positions[missing[k]] = from + step * (k + 1);
    }
    i = after;
  }

  final outColors = <RgbaColor>[colors.first!];
  final outStops = <double>[positions.first!];
  for (var j = 1; j < colors.length; j++) {
    final color = colors[j];
    if (color == null) {
      continue;
    }
    final hint = colors[j - 1] == null ? positions[j - 1] : null;
    _addSegment(
      outColors,
      outStops,
      outColors.last,
      outStops.last,
      color,
      positions[j]!,
      hint,
    );
  }
  if (outColors.length == 1) {
    // A single color stop paints a solid color.
    outColors.add(outColors.first);
    outStops.add(outStops.first);
  }
  return (outColors, outStops);
}

/// Adds the stops that blend [fromColor] at [from] into [toColor] at [to],
/// with an optional color [hint] between them.
void _addSegment(
  List<RgbaColor> colors,
  List<double> stops,
  RgbaColor fromColor,
  double from,
  RgbaColor toColor,
  double to,
  double? hint,
) {
  final distance = to - from;
  if (hint == null || distance <= 0) {
    _addLinear(colors, stops, fromColor, from, toColor, to);
    return;
  }
  final hintPosition = hint.clamp(from, to);
  final left = hintPosition - from;
  final right = to - hintPosition;
  if ((left - right).abs() < 1e-9) {
    // A hint halfway between the colors changes nothing.
    _addLinear(colors, stops, fromColor, from, toColor, to);
    return;
  }
  if (left < 1e-9) {
    // A hint at a color stop makes a hard edge.
    _addLinear(colors, stops, fromColor, from, toColor, from);
    _addLinear(colors, stops, toColor, from, toColor, to);
    return;
  }
  if (right < 1e-9) {
    _addLinear(colors, stops, fromColor, from, fromColor, to);
    _addLinear(colors, stops, fromColor, to, toColor, to);
    return;
  }

  // Browsers draw the curve that a hint makes with 9 extra stops, placed
  // more densely on the longer side. Use the same stops, so that the
  // result matches them.
  final List<double> positions;
  if (left > right) {
    positions = [
      for (var i = 0; i < 7; i++) from + left * (7 + i) / 13,
      hintPosition + right / 3,
      hintPosition + right * 2 / 3,
    ];
  } else {
    positions = [
      from + left / 3,
      from + left * 2 / 3,
      for (var i = 0; i < 7; i++) hintPosition + right * i / 13,
    ];
  }
  final exponent = math.log(0.5) / math.log(left / distance);
  var previousColor = fromColor;
  var previous = from;
  for (final position in positions) {
    final weight = math.pow((position - from) / distance, exponent);
    final color = RgbaColor.lerp(fromColor, toColor, weight.toDouble());
    _addLinear(colors, stops, previousColor, previous, color, position);
    previousColor = color;
    previous = position;
  }
  _addLinear(colors, stops, previousColor, previous, toColor, to);
}

/// Adds the stops that blend [fromColor] at [from] in a straight line into
/// [toColor] at [to].
void _addLinear(
  List<RgbaColor> colors,
  List<double> stops,
  RgbaColor fromColor,
  double from,
  RgbaColor toColor,
  double to,
) {
  if (to > from && fromColor.alpha != toColor.alpha) {
    // Flutter blends colors without premultiplying alpha, but CSS
    // premultiplies it. Approximate the CSS blend with extra stops.
    const steps = 16;
    for (var step = 1; step < steps; step++) {
      final t = step / steps;
      colors.add(RgbaColor.lerp(fromColor, toColor, t));
      stops.add(from + (to - from) * t);
    }
  }
  colors.add(toColor);
  stops.add(to);
}

/// The average color of the color stops spread evenly, which CSS paints
/// for a repeating gradient whose repeating part has no length.
Color averageColor(List<GradientItem> items) {
  final stops = [
    for (final item in items)
      if (item is ColorStop)
        for (var i = 0; i < math.max(1, item.positions.length); i++)
          item.color,
  ];
  if (stops.length == 1) {
    return stops.first.toColor();
  }
  // Each segment between two neighbors adds the average of its ends.
  var red = 0.0;
  var green = 0.0;
  var blue = 0.0;
  var alpha = 0.0;
  for (var i = 1; i < stops.length; i++) {
    for (final color in [stops[i - 1], stops[i]]) {
      red += color.red * color.alpha;
      green += color.green * color.alpha;
      blue += color.blue * color.alpha;
      alpha += color.alpha;
    }
  }
  if (alpha == 0) {
    return RgbaColor.transparent.toColor();
  }
  final count = 2.0 * (stops.length - 1);
  final average = RgbaColor(
    red / alpha,
    green / alpha,
    blue / alpha,
    alpha / count,
  );
  return average.toColor();
}

/// [items] with every color's opacity multiplied by [factor].
List<GradientItem> scaleItemsAlpha(List<GradientItem> items, double factor) {
  return [
    for (final item in items)
      if (item is ColorStop)
        ColorStop(item.color.withAlphaScaled(factor), item.positions)
      else
        item,
  ];
}

/// The color at [position], given [colors] at [stops], as Flutter blends
/// them. At a hard stop, [after] picks the color just after [position].
/// Otherwise it picks the color just before.
RgbaColor colorAt(
  List<RgbaColor> colors,
  List<double> stops,
  double position, {
  required bool after,
}) {
  final next = after
      ? stops.indexWhere((stop) => stop > position)
      : stops.indexWhere((stop) => stop >= position);
  if (next == 0) {
    return colors.first;
  }
  if (next < 0) {
    return colors.last;
  }
  final from = stops[next - 1];
  final to = stops[next];
  final t = to > from ? (position - from) / (to - from) : 1.0;
  return RgbaColor.lerp(colors[next - 1], colors[next], t.clamp(0.0, 1.0));
}

/// Shifts the repeating part of a repeating gradient, from the first stop
/// to the last, so that it starts at 0.
///
/// Flutter can only repeat a radial gradient from its center, but the
/// repeating part may start anywhere. So this cuts the part where the
/// center falls, and moves the piece after the cut to the start. Returns
/// stops from 0 to 1, where 1 is the length of the repeating part.
(List<RgbaColor>, List<double>) wrapRepeatingStops(
  List<RgbaColor> colors,
  List<double> stops,
) {
  final first = stops.first;
  final period = stops.last - first;
  final parts = [for (final stop in stops) (stop - first) / period];
  // The part of the repeating part that the center gets.
  final cut = (-first / period) % 1.0;
  if (cut < 1e-9 || cut > 1 - 1e-9) {
    return (colors, parts);
  }
  final outColors = <RgbaColor>[colorAt(colors, parts, cut, after: true)];
  final outStops = <double>[0];
  for (var i = 0; i < parts.length; i++) {
    if (parts[i] > cut) {
      outColors.add(colors[i]);
      outStops.add(parts[i] - cut);
    }
  }
  for (var i = 0; i < parts.length; i++) {
    if (parts[i] < cut) {
      outColors.add(colors[i]);
      outStops.add(parts[i] + 1 - cut);
    }
  }
  outColors.add(colorAt(colors, parts, cut, after: false));
  outStops.add(1);
  return (outColors, outStops);
}

/// Drops the stops before 0, and starts with the color at 0 instead.
/// Radial gradients need this, because a circle can't have a negative
/// radius.
(List<RgbaColor>, List<double>) cutStopsBeforeZero(
  List<RgbaColor> colors,
  List<double> stops,
) {
  if (stops.first >= 0) {
    return (colors, stops);
  }
  final outColors = <RgbaColor>[colorAt(colors, stops, 0, after: true)];
  final outStops = <double>[0];
  for (var i = 0; i < stops.length; i++) {
    if (stops[i] > 0) {
      outColors.add(colors[i]);
      outStops.add(stops[i]);
    }
  }
  if (outColors.length == 1) {
    outColors.add(outColors.first);
    outStops.add(0);
  }
  return (outColors, outStops);
}

/// A CSS `<position>`, such as `center` or `right 10px top 20%`. It says
/// where the center of a radial or conic gradient is.
@immutable
class BoxPosition {
  /// Creates a position from its [x] and [y] parts.
  const BoxPosition(this.x, this.y);

  /// The center of the box.
  static const center = BoxPosition(BoxOffset.center, BoxOffset.center);

  /// How far from the left edge.
  final BoxOffset x;

  /// How far from the top edge.
  final BoxOffset y;

  /// This position on a box of [size], in pixels from its top-left corner.
  Offset resolve(Size size) {
    return Offset(x.resolve(size.width), y.resolve(size.height));
  }

  /// Writes this position the way CSS does, such as `50% 50%`.
  String toCss() {
    if (!x.fromEnd && !y.fromEnd) {
      return '${x.offset.toCss()} ${y.offset.toCss()}';
    }
    final xSide = x.fromEnd ? 'right' : 'left';
    final ySide = y.fromEnd ? 'bottom' : 'top';
    return '$xSide ${x.offset.toCss()} $ySide ${y.offset.toCss()}';
  }

  @override
  bool operator ==(Object other) =>
      other is BoxPosition && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

/// One part of a [BoxPosition]: an [offset] from the left or top edge, or,
/// if [fromEnd] is true, from the right or bottom edge.
@immutable
class BoxOffset {
  /// Creates an offset.
  const BoxOffset(this.offset, {this.fromEnd = false});

  /// Halfway across.
  static const center = BoxOffset(StopPosition.percent(50));

  /// The distance from the edge, in percent of the box or in pixels.
  final StopPosition offset;

  /// Whether [offset] is from the right or bottom edge.
  final bool fromEnd;

  /// This offset in pixels from the left or top edge of a box [length]
  /// pixels across.
  double resolve(double length) {
    final distance =
        offset.isPercent ? length * offset.value / 100 : offset.value;
    return fromEnd ? length - distance : distance;
  }

  @override
  bool operator ==(Object other) =>
      other is BoxOffset && other.offset == offset && other.fromEnd == fromEnd;

  @override
  int get hashCode => Object.hash(offset, fromEnd);
}

/// The [Alignment] of [point], in pixels from the top-left corner of a box
/// of [size].
Alignment alignmentOf(Offset point, Size size) {
  return Alignment(
    size.width == 0 ? 0 : point.dx / (size.width / 2) - 1,
    size.height == 0 ? 0 : point.dy / (size.height / 2) - 1,
  );
}

/// Writes [value] without a trailing `.0`, such as `45` or `162.42`.
String formatNumber(double value) {
  if (value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  return value.toString();
}
