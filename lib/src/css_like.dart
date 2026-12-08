import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:gradient_like_css/src/web_colors.dart';

/// Creates a [LinearGradient] the way you write a CSS `linear-gradient()`.
///
/// ```dart
/// BoxDecoration(
///   gradient: linearGradient(-225, ['#69EACB', '#EACCF8 48%', '#6654F1']),
/// );
/// ```
///
/// [angleOrEndAlignment] sets the direction of the gradient. It accepts:
///
/// * a [num], read as an angle in degrees, like the CSS `<angle>` value.
///   `0` points up, `90` points right, and the angle grows clockwise.
/// * an [Alignment], read as the point the gradient ends at, like the CSS
///   `to <side-or-corner>` value. For example, [Alignment.centerRight] means
///   `to right`. The gradient starts at the opposite point.
/// * `null`, which means `180`, the CSS default (top to bottom).
///
/// Any other type throws a [FormatException].
///
/// [colorStopList] lists the colors and their stops. Each entry is a string
/// of up to three space-separated parts: a color, then up to two optional
/// stops, such as `'red'`, `'red 40%'` or `'red 40% 60%'`.
///
/// * A color is a CSS color name, such as `'orange'` (any case), or a hex
///   code that starts with `#`, such as `'#E66465'` or `'#F80'`.
/// * A stop is a percentage, such as `'12.34%'`.
///
/// Entries without stops are spread evenly between their neighbors, as in
/// CSS. A `null` or empty [colorStopList], or an entry that can't be read,
/// throws a [FormatException].
LinearGradient linearGradient(
  Object? angleOrEndAlignment,
  List<String>? colorStopList,
) {
  final endAlignment = _getEndAlignment(angleOrEndAlignment);
  final (colors, stops) = _getColorsAndStops(colorStopList);

  return LinearGradient(
    begin: -endAlignment,
    end: endAlignment,
    colors: colors,
    stops: stops,
  );
}

Alignment _getEndAlignment(Object? angleOrEndAlignment) {
  if (angleOrEndAlignment == null) {
    return Alignment.bottomCenter;
  } else if (angleOrEndAlignment is num) {
    final angle = angleOrEndAlignment.toDouble();
    return _degreesToAlignment(angle - 90);
  } else if (angleOrEndAlignment is Alignment) {
    return angleOrEndAlignment;
  } else {
    throw const FormatException(
      'The "angleOrEndAlignment" argument must be a num, an Alignment, '
      'or null.',
    );
  }
}

(List<Color>, List<double>) _getColorsAndStops(List<String>? colorStopList) {
  const badListMessage =
      'Each entry of the "colorStopList" argument must be a color followed '
      'by up to two stops, separated by spaces, such as "yellow 40% 60%".';

  final colors = <Color>[];
  final stops = <double>[];

  if (colorStopList == null || colorStopList.isEmpty) {
    throw const FormatException(badListMessage);
  }

  for (final param in colorStopList) {
    var colorCode = '';
    var percentage1 = '';
    var percentage2 = '';

    final splitParam = param.split(' ');
    if (splitParam.isEmpty || splitParam.length > 3) {
      throw const FormatException(badListMessage);
    }
    if (splitParam.isNotEmpty) {
      colorCode = splitParam[0];
    }
    if (splitParam.length > 1) {
      percentage1 = splitParam[1];
    }
    if (splitParam.length > 2) {
      percentage2 = splitParam[2];
    }

    final color = _codeToColor(colorCode);
    final stop1 = _percentageStringToStop(percentage1);
    if (percentage2.isEmpty) {
      colors.add(color);
      stops.add(stop1);
    } else {
      colors
        ..add(color)
        ..add(color);
      stops
        ..add(stop1)
        ..add(_percentageStringToStop(percentage2));
    }
  }

  if (stops.first.isNaN) {
    stops.first = 0.0;
  }
  if (stops.last.isNaN) {
    stops.last = 1.0;
  }
  stops.asMap().forEach((index, stop) {
    if (stop.isNaN) {
      final start = index;
      var end = start;
      while (stops[end + 1].isNaN) {
        end++;
      }
      final previousStop = stops[start - 1];
      final nextStop = stops[end + 1];
      final range = end - index + 1;
      final separation = (nextStop - previousStop) / (range + 1);

      for (var i = 0; i < range; i++) {
        stops[index + i] = double.parse(
          (previousStop + separation * (i + 1)).toStringAsPrecision(8),
        );
      }
    }
  });
  return (colors, stops);
}

double _percentageStringToStop(String percentageString) {
  const badStopMessage =
      'Bad stop format. A stop must be a percentage, such as "12.34%".';

  if (percentageString.isEmpty) {
    return double.nan;
  }
  if (!percentageString.endsWith('%')) {
    throw const FormatException(badStopMessage);
  }

  try {
    return double.parse(percentageString.replaceAll('%', '')) / 100;
  } on Exception {
    throw const FormatException(badStopMessage);
  }
}

Color _codeToColor(String code) {
  final webColor = WebColors.of(code);
  if (webColor != X11Colors.None) {
    return webColor.color;
  }
  return Color(_makeHexCode(code));
}

int _makeHexCode(String code) {
  final hexColorCodeExp = RegExp(r'^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$');
  if (hexColorCodeExp.allMatches(code).length != 1) {
    throw const FormatException(
      'Bad color format. A color must be a CSS color name or a hex code '
      'that starts with "#", such as "#E66465" or "#F80".',
    );
  }

  String hexCode;
  if (code.length == 4) {
    final r = code[1];
    final g = code[2];
    final b = code[3];
    hexCode = '0xFF$r$r$g$g$b$b';
  } else {
    hexCode = code.replaceFirst('#', '0xFF');
  }

  return int.parse(hexCode);
}

Alignment _degreesToAlignment(double degrees) {
  final verticalOrHorizontal = _getVerticalOrHorizontal(degrees);
  if (verticalOrHorizontal != null) {
    return verticalOrHorizontal;
  }

  final x = _x(degrees);
  final y = _y(degrees);
  final xAbs = x.abs();
  final yAbs = y.abs();

  if ((0.0 < xAbs && xAbs < 1.0) || (0.0 < yAbs && yAbs < 1.0)) {
    final magnification = (1 / xAbs) < (1 / yAbs) ? (1 / xAbs) : (1 / yAbs);
    return Alignment(x, y) * magnification;
  } else {
    return Alignment(x, y);
  }
}

Alignment? _getVerticalOrHorizontal(double degrees) {
  var modDeg = degrees % 360;
  if (degrees < 0.0 && modDeg != 0.0) {
    modDeg -= 360;
  }

  if (modDeg == 0.0 || modDeg == -0.0) {
    return Alignment.centerRight;
  }
  if (modDeg == 90.0 || modDeg == -270.0) {
    return Alignment.bottomCenter;
  }
  if (modDeg == 180.0 || modDeg == -180.0) {
    return Alignment.centerLeft;
  }
  if (modDeg == 270.0 || modDeg == -90.0) {
    return Alignment.topCenter;
  }
  return null;
}

double _x(double degrees) {
  final radians = degrees / 180.0 * math.pi;
  return double.parse(math.cos(radians).toStringAsPrecision(8));
}

double _y(double degrees) {
  final radians = degrees / 180.0 * math.pi;
  return double.parse(math.sin(radians).toStringAsPrecision(8));
}
