import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/rendering.dart' show Matrix4;

import 'gradient_spec.dart';

/// A size keyword of a CSS radial gradient, such as `closest-side`.
enum RadialExtent {
  /// The ending shape just touches the closest side of the box.
  closestSide('closest-side', closest: true, corner: false),

  /// The ending shape goes through the closest corner of the box.
  closestCorner('closest-corner', closest: true, corner: true),

  /// The ending shape just touches the farthest side of the box.
  farthestSide('farthest-side', closest: false, corner: false),

  /// The ending shape goes through the farthest corner of the box. This is
  /// the default.
  farthestCorner('farthest-corner', closest: false, corner: true);

  const RadialExtent(this.css, {required this.closest, required this.corner});

  /// How CSS writes the keyword.
  final String css;

  /// Whether the shape is fitted to the closest side or corner.
  final bool closest;

  /// Whether the shape goes through a corner, not just touches a side.
  final bool corner;
}

/// Everything a CSS `radial-gradient()` says, before it is fitted to a box.
@immutable
class RadialGradientSpec {
  /// Creates a radial gradient.
  ///
  /// The size is either an [extent] or explicit [radii]: one length for a
  /// circle, or two lengths or percentages for an ellipse. [items] follow
  /// the same rules as in [GradientSpec].
  const RadialGradientSpec({
    required this.circle,
    this.extent,
    this.radii = const [],
    this.center = BoxPosition.center,
    required this.items,
    this.repeating = false,
  });

  /// Whether the ending shape is a circle. Otherwise it is an ellipse.
  final bool circle;

  /// The size as a keyword, or `null` if [radii] gives it.
  final RadialExtent? extent;

  /// The size as one radius for a circle, or two for an ellipse, or empty
  /// if [extent] gives it.
  final List<StopPosition> radii;

  /// Where the center of the gradient is.
  final BoxPosition center;

  /// The color stops and color hints, in order.
  final List<GradientItem> items;

  /// Whether this is a `repeating-radial-gradient()`.
  final bool repeating;

  /// This gradient with every color's opacity multiplied by [factor].
  RadialGradientSpec withAlphaScaled(double factor) {
    return RadialGradientSpec(
      circle: circle,
      extent: extent,
      radii: radii,
      center: center,
      items: scaleItemsAlpha(items, factor),
      repeating: repeating,
    );
  }

  /// The horizontal and vertical radius of the ending shape on a box of
  /// [size], with its center at [point].
  (double, double) _radii(Size size, Offset point) {
    final extent = this.extent;
    if (extent == null) {
      if (circle) {
        return (radii.first.value, radii.first.value);
      }
      final x = BoxOffset(radii[0]).resolve(size.width);
      final y = BoxOffset(radii[1]).resolve(size.height);
      return (x, y);
    }

    // The distances from the center to the closest or the farthest side,
    // across and down.
    final left = point.dx.abs();
    final right = (size.width - point.dx).abs();
    final top = point.dy.abs();
    final bottom = (size.height - point.dy).abs();
    final pick = extent.closest ? math.min : math.max;
    final x = pick(left, right);
    final y = pick(top, bottom);

    if (circle) {
      final radius = extent.corner ? math.sqrt(x * x + y * y) : pick(x, y);
      return (radius, radius);
    }
    if (extent.corner) {
      // An ellipse through a corner has the shape it would have touching
      // the two sides at that corner, so it is sqrt(2) times as big.
      return (x * math.sqrt2, y * math.sqrt2);
    }
    return (x, y);
  }

  /// Works out the plain [RadialGradient] that paints this gradient exactly
  /// as CSS does on a box of [size].
  RadialGradient resolve(Size size) {
    final point = center.resolve(size);
    final alignment = alignmentOf(point, size);
    final (radiusX, radiusY) = _radii(size, point);

    if (size.isEmpty || radiusX < 1e-6 || radiusY < 1e-6) {
      // CSS paints an ending shape with no size as one that is tiny, so the
      // box gets the last color, or the average color if it repeats.
      final last = items.whereType<ColorStop>().last.color.toColor();
      return _solid(repeating ? averageColor(items) : last, alignment);
    }

    // The color stops lie on the line from the center to the right, which
    // is as long as the horizontal radius.
    var (colors, stops) = resolveColorStops(items, radiusX);
    double radius;
    TileMode tileMode;
    if (repeating) {
      final period = stops.last - stops.first;
      if (period < 1e-9) {
        // The repeating part has no length. CSS paints the average color.
        return _solid(averageColor(items), alignment);
      }
      (colors, stops) = wrapRepeatingStops(colors, stops);
      radius = radiusX * period;
      tileMode = TileMode.repeated;
    } else {
      (colors, stops) = cutStopsBeforeZero(colors, stops);
      // Stops can lie after 100%. Make the circle big enough to cover them
      // all, because Flutter only takes stops from 0 to 1.
      final last = math.max(1.0, stops.last);
      stops = [for (final stop in stops) stop / last];
      radius = radiusX * last;
      tileMode = TileMode.clamp;
    }

    return RadialGradient(
      center: alignment,
      radius: radius / size.shortestSide,
      colors: [for (final color in colors) color.toColor()],
      stops: [for (final stop in stops) stop.clamp(0.0, 1.0)],
      tileMode: tileMode,
      transform: radiusX == radiusY
          ? null
          : EllipseTransform(alignment, radiusY / radiusX),
    );
  }

  static RadialGradient _solid(Color color, Alignment center) {
    return RadialGradient(
      center: center,
      colors: [color, color],
      stops: const [0, 1],
    );
  }

  /// Writes this gradient the way CSS does.
  String toCss() {
    final name = repeating ? 'repeating-radial-gradient' : 'radial-gradient';
    final size = extent?.css ?? [for (final r in radii) r.toCss()].join(' ');
    final shape = circle ? 'circle' : 'ellipse';
    final parts = [
      '$shape $size at ${center.toCss()}',
      for (final item in items) item.toCss(),
    ];
    return '$name(${parts.join(', ')})';
  }

  @override
  bool operator ==(Object other) =>
      other is RadialGradientSpec &&
      other.circle == circle &&
      other.extent == extent &&
      listEquals(other.radii, radii) &&
      other.center == center &&
      other.repeating == repeating &&
      listEquals(other.items, items);

  @override
  int get hashCode {
    return Object.hash(
      circle,
      extent,
      Object.hashAll(radii),
      center,
      repeating,
      Object.hashAll(items),
    );
  }
}

/// Squashes a circular gradient into an ellipse: scales it vertically by
/// [scaleY] around [center].
@immutable
class EllipseTransform extends GradientTransform {
  /// Creates the transform.
  const EllipseTransform(this.center, this.scaleY);

  /// The center of the gradient.
  final Alignment center;

  /// The vertical radius divided by the horizontal radius.
  final double scaleY;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final point = center.withinRect(bounds);
    // y' = scaleY * y + point.dy * (1 - scaleY), so the center stays put.
    return Matrix4.identity()
      ..setEntry(1, 1, scaleY)
      ..setEntry(1, 3, point.dy * (1 - scaleY));
  }

  @override
  bool operator ==(Object other) =>
      other is EllipseTransform &&
      other.center == center &&
      other.scaleY == scaleY;

  @override
  int get hashCode => Object.hash(center, scaleY);
}
