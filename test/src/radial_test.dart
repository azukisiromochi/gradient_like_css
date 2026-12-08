import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';
import 'package:gradient_like_css/src/radial_spec.dart';

import '../helpers.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);
const purple = Color(0xFF800080);

/// Red and blue mixed 1 to 3.
const bluish = Color(0xFF4000BF);

/// Parses [css] and writes it back as CSS, which shows what was read.
String read(String css) => radialGradient(css).toCss();

RadialGradient resolve(String css, double width, double height) {
  return radialGradient(css).resolve(Size(width, height));
}

/// Checks the center, the radius in pixels on a box of [size], and how
/// much the shape is squashed: 1 for a circle.
void expectShape(
  RadialGradient gradient,
  Size size, {
  required Alignment center,
  required double radius,
  double scaleY = 1,
}) {
  expectAlignment(gradient.center, center, 'center');
  expect(
    gradient.radius * size.shortestSide,
    closeTo(radius, 1e-9),
    reason: 'radius',
  );
  final transform = gradient.transform;
  if (scaleY == 1) {
    expect(transform, isNull, reason: 'transform');
  } else {
    expect(transform, isA<EllipseTransform>());
    final ellipse = transform as EllipseTransform;
    expect(ellipse.scaleY, closeTo(scaleY, 1e-9), reason: 'scaleY');
    expectAlignment(ellipse.center, center, 'transform center');
  }
}

/// Checks the colors and the stops.
void expectStops(
  RadialGradient gradient,
  List<Color> colors,
  List<double> stops,
) {
  expect(gradient.colors, colors, reason: 'colors');
  expect(gradient.stops, hasLength(stops.length), reason: 'stops');
  for (var i = 0; i < stops.length; i++) {
    expect(gradient.stops![i], closeTo(stops[i], 1e-9), reason: 'stop $i');
  }
}

/// Matches a [FormatException] whose message contains [text].
Matcher throwsFormat(String text) {
  return throwsA(
    isA<FormatException>().having((e) => e.message, 'message', contains(text)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('reads', () {
    test('the arguments alone, the function and a declaration', () {
      const expected =
          'radial-gradient(circle farthest-corner at 50% 50%, #ff0000, '
          '#0000ff)';
      expect(read('circle, red, blue'), expected);
      expect(read('radial-gradient(circle, red, blue)'), expected);
      expect(read('background: Radial-Gradient(circle, red, blue);'), expected);
    });
    test('no shape, size or center', () {
      expect(
        read('red, blue'),
        'radial-gradient(ellipse farthest-corner at 50% 50%, #ff0000, '
        '#0000ff)',
      );
    });
    test('a size keyword, in either order with the shape', () {
      expect(read('closest-side, red, blue'), contains('ellipse closest-side'));
      expect(
        read('farthest-side circle, red, blue'),
        contains('circle farthest-side'),
      );
      expect(
        read('ellipse closest-corner, red, blue'),
        contains('ellipse closest-corner'),
      );
    });
    test('one length makes a circle, two make an ellipse', () {
      expect(read('50px, red, blue'), contains('circle 50px at'));
      expect(read('circle 1in, red, blue'), contains('circle 96px at'));
      expect(read('60% 40px, red, blue'), contains('ellipse 60% 40px at'));
      expect(read('ellipse 0 30%, red, blue'), contains('ellipse 0px 30% at'));
    });
    test('the center', () {
      String center(String position) {
        final css = read('at $position, red, blue');
        return css.substring(css.indexOf(' at ') + 4, css.indexOf(', #'));
      }

      expect(center('center'), '50% 50%');
      expect(center('top'), '50% 0%');
      expect(center('right'), '100% 50%');
      expect(center('30px'), '30px 50%');
      expect(center('30% 40px'), '30% 40px');
      expect(center('left bottom'), '0% 100%');
      expect(center('bottom left'), '0% 100%');
      expect(center('center left'), '0% 50%');
      expect(center('20px top'), '20px 0%');
      expect(center('left 10px top'), '10px 0%');
      expect(center('right 10px bottom 20%'), 'right 10px bottom 20%');
      expect(center('top 5px center'), '50% 5px');
      expect(center('bottom 0 right 1in'), 'right 96px bottom 0px');
    });
    test('the shape, the size and the center together', () {
      expect(
        read('radial-gradient(circle 40px at left 10px top, red, blue)'),
        'radial-gradient(circle 40px at 10px 0%, #ff0000, #0000ff)',
      );
    });
    test('color stops and hints, as in linear gradients', () {
      expect(
        read('circle, red 10px 20%, 30%, blue'),
        'radial-gradient(circle farthest-corner at 50% 50%, '
        '#ff0000 10px 20%, 30%, #0000ff)',
      );
    });
    test('repeating-radial-gradient()', () {
      final gradient = radialGradient('repeating-radial-gradient(red, blue)');
      expect(gradient.isRepeating, isTrue);
      expect(radialGradient('red, blue').isRepeating, isFalse);
      final repeating = repeatingRadialGradient('red, blue 20px');
      expect(repeating.isRepeating, isTrue);
      expect(repeating.toCss(), startsWith('repeating-radial-gradient('));
    });
  });

  group('rejects', () {
    test('a wrong size', () {
      expect(
        () => read('circle 10px 20px, red'),
        throwsFormat('A circle takes one size'),
      );
      expect(
        () => read('ellipse 10px, red'),
        throwsFormat('An ellipse needs two sizes'),
      );
      expect(() => read('circle 10%, red'), throwsFormat('must be a length'));
      expect(() => read('10%, red'), throwsFormat('must be a length'));
      expect(
        () => read('circle -10px, red'),
        throwsFormat("can't be negative"),
      );
      expect(
        () => read('10px 20px 30px, red'),
        throwsFormat('Too many sizes'),
      );
      expect(
        () => read('closest-side 10px, red'),
        throwsFormat('size is given twice'),
      );
      expect(
        () => read('10px circle 20px, red'),
        throwsFormat('size is given twice'),
      );
      expect(
        () => read('circle ellipse, red'),
        throwsFormat('shape is given twice'),
      );
      expect(() => read('circle 2em, red'), throwsFormat('"em"'));
    });
    test('a wrong center', () {
      expect(() => read('circle at, red'), throwsFormat('after "at"'));
      expect(() => read('at top 10px, red'), throwsFormat('across, then down'));
      expect(() => read('at left right, red'), throwsFormat('across'));
      expect(
        () => read('at center 10px top, red'),
        throwsFormat("center can't have an offset"),
      );
      expect(
        () => read('at left 10px right, red'),
        throwsFormat('same direction twice'),
      );
      expect(
        () => read('at left 1px top 2px 3px, red'),
        throwsFormat('Too many values'),
      );
    });
    test('other words before the first color', () {
      expect(() => read('circle big, red'), throwsFormat('Unexpected "big"'));
    });
    test('no color', () {
      expect(() => read('circle at top'), throwsFormat('at least one color'));
    });
    test('other gradients', () {
      expect(
        () => read('linear-gradient(red, blue)'),
        throwsFormat('Use linearGradient()'),
      );
      expect(
        () => read('repeating-linear-gradient(red, blue)'),
        throwsFormat('Use repeatingLinearGradient()'),
      );
      expect(
        () => repeatingRadialGradient('radial-gradient(red, blue)'),
        throwsFormat('Use radialGradient()'),
      );
      expect(
        () => linearGradient('radial-gradient(red, blue)'),
        throwsFormat('Use radialGradient()'),
      );
      expect(
        () => linearGradient('repeating-radial-gradient(red, blue)'),
        throwsFormat('Use repeatingRadialGradient()'),
      );
    });
  });

  group('size', () {
    const wide = Size(200, 100);

    test('the default is an ellipse through the farthest corner', () {
      // The ellipse has the shape of the box, sqrt(2) times as big.
      expectShape(
        resolve('red, blue', 200, 100),
        wide,
        center: Alignment.center,
        radius: 100 * math.sqrt2,
        scaleY: 0.5,
      );
    });

    test('circle closest-side', () {
      expectShape(
        resolve('circle closest-side, red, blue', 200, 100),
        wide,
        center: Alignment.center,
        radius: 50,
      );
    });

    test('circle farthest-corner from a corner', () {
      expectShape(
        resolve('circle at top left, red, blue', 300, 400),
        const Size(300, 400),
        center: Alignment.topLeft,
        radius: 500,
      );
    });

    test('circle closest-corner', () {
      expectShape(
        resolve('circle closest-corner at 100px 50px, red, blue', 400, 200),
        const Size(400, 200),
        center: const Alignment(-0.5, -0.5),
        radius: math.sqrt(100 * 100 + 50 * 50),
      );
    });

    test('circle farthest-side', () {
      expectShape(
        resolve('circle farthest-side at 50px 30px, red, blue', 200, 100),
        wide,
        center: const Alignment(-0.5, -0.4),
        radius: 150,
      );
    });

    test('ellipse farthest-side from the right and the bottom', () {
      expectShape(
        resolve(
          'ellipse farthest-side at right 50px bottom 50px, red, blue',
          200,
          100,
        ),
        wide,
        center: const Alignment(0.5, 0),
        radius: 150,
        scaleY: 50 / 150,
      );
    });

    test('ellipse closest-corner keeps the shape of closest-side', () {
      expectShape(
        resolve('closest-corner at 40px 30px, red, blue', 200, 100),
        wide,
        center: const Alignment(-0.6, -0.4),
        radius: 40 * math.sqrt2,
        scaleY: 30 / 40,
      );
    });

    test('ellipse with percentages of the box', () {
      expectShape(
        resolve('ellipse 50% 25%, red, blue', 200, 100),
        wide,
        center: Alignment.center,
        radius: 100,
        scaleY: 0.25,
      );
    });

    test('circle with a length', () {
      expectShape(
        resolve('circle 30px, red, blue', 200, 100),
        wide,
        center: Alignment.center,
        radius: 30,
      );
    });

    test('a shape with no size paints the last color', () {
      final gradient = resolve('closest-side at 0 0, red, blue', 50, 50);
      expect(gradient.colors, [blue, blue]);
    });
  });

  group('color stops', () {
    const square = Size.square(300);

    test('px and % along the horizontal radius', () {
      final gradient = resolve('circle 100px, red 20px, blue 50%', 300, 300);
      expectShape(gradient, square, center: Alignment.center, radius: 100);
      expectStops(gradient, [red, blue], [0.2, 0.5]);
      expect(gradient.tileMode, TileMode.clamp);
    });

    test('stops after 100% make the circle bigger', () {
      final gradient = resolve('circle 100px, red, blue 200%', 300, 300);
      expectShape(gradient, square, center: Alignment.center, radius: 200);
      expectStops(gradient, [red, blue], [0, 1]);
    });

    test('stops before 0% start with the color at the center', () {
      final gradient = resolve('circle 100px, red -100%, blue', 300, 300);
      expectShape(gradient, square, center: Alignment.center, radius: 100);
      expectStops(gradient, [purple, blue], [0, 1]);
    });

    test('a repeating gradient repeats from the center', () {
      // Red at 10px and blue at 50px, repeating every 40px. So the center
      // gets the color 30px after a red: a quarter red, three quarters blue.
      final gradient = resolve(
        'repeating-radial-gradient(circle 100px, red 10px, blue 50px)',
        300,
        300,
      );
      expectShape(gradient, square, center: Alignment.center, radius: 40);
      expectStops(
        gradient,
        [bluish, blue, red, bluish],
        [0, 0.25, 0.25, 1],
      );
      expect(gradient.tileMode, TileMode.repeated);
    });

    test('a repeating gradient that starts at the center', () {
      final gradient = resolve(
        'repeating-radial-gradient(circle, red, blue 20px)',
        300,
        300,
      );
      expectShape(gradient, square, center: Alignment.center, radius: 20);
      expectStops(gradient, [red, blue], [0, 1]);
    });

    test('a repeating gradient with no length paints one color', () {
      final gradient = resolve(
        'repeating-radial-gradient(red 10px, blue 10px)',
        300,
        300,
      );
      expect(gradient.colors, [purple, purple]);
    });
  });

  group('the gradient object', () {
    test('is cached, and equal for the same CSS', () {
      expect(
        identical(radialGradient('red, blue'), radialGradient('red, blue')),
        isTrue,
      );
      expect(
        radialGradient('red, blue'),
        radialGradient('radial-gradient(red, blue)'),
      );
      expect(
        radialGradient('red, blue').hashCode,
        radialGradient('radial-gradient(red, blue)').hashCode,
      );
      expect(radialGradient('red, blue'), isNot(radialGradient('red, lime')));
    });

    test('is still a RadialGradient', () {
      expect(radialGradient('red, blue'), isA<RadialGradient>());
    });

    test('scale scales the opacity of every color', () {
      final scaled = radialGradient('circle, red, blue').scale(0.5);
      expect(scaled, isA<CssRadialGradient>());
      expect(scaled.toCss(), contains('#ff000080, #0000ff80'));
    });

    test('lerp fades one out and the other in', () {
      final a = radialGradient('circle, red, blue');
      final b = radialGradient('ellipse at top, lime, white');
      final quarter = Gradient.lerp(a, b, 0.25)!;
      expect(
        (quarter as CssRadialGradient).toCss(),
        contains('#ff000080, #0000ff80'),
      );
      expect(Gradient.lerp(a, b, 1), b);
      final faded = Gradient.lerp(a, null, 0.5)! as CssRadialGradient;
      expect(faded.toCss(), contains('#ff000080, #0000ff80'));
    });

    test('createShader paints on a box of any size', () {
      final gradient = radialGradient('ellipse at 30% 40%, red, blue');
      const rect = Rect.fromLTWH(10, 20, 200, 100);
      expect(gradient.createShader(rect), isA<ui.Shader>());
      final repeating = repeatingRadialGradient('circle, red, blue 10px');
      expect(
        repeating.createShader(const Rect.fromLTWH(0, 0, 50, 80)),
        isA<ui.Shader>(),
      );
    });

    test('toString shows the CSS', () {
      expect(
        radialGradient('circle, red, blue').toString(),
        'CssRadialGradient(radial-gradient(circle farthest-corner at 50% 50%, '
        '#ff0000, #0000ff))',
      );
    });
  });
}
