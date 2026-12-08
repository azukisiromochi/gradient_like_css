import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

import '../helpers.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);

LinearGradient resolve(String css, double width, double height) {
  return linearGradient(css).resolve(Size(width, height));
}

void main() {
  group('gradient line', () {
    test('45deg on a square box goes corner to corner', () {
      final gradient = resolve('45deg, red, blue', 300, 300);
      expectAlignment(gradient.begin, Alignment.bottomLeft);
      expectAlignment(gradient.end, Alignment.topRight);
    });

    test('45deg on a wide box keeps the angle at 45 degrees', () {
      // The line is |200 sin 45| + |100 cos 45| = 212.13 px long, so its
      // end is (75, -75) px from the center: (0.75, -1.5) as an Alignment.
      final gradient = resolve('45deg, red, blue', 200, 100);
      expectAlignment(gradient.begin, const Alignment(-0.75, 1.5));
      expectAlignment(gradient.end, const Alignment(0.75, -1.5));
    });

    test('sides are the same as angles', () {
      for (final (side, angle) in [
        ('to top', '0deg'),
        ('to right', '90deg'),
        ('to bottom', '180deg'),
        ('to left', '270deg'),
      ]) {
        expectGradient(
          resolve('$side, red, blue', 200, 100),
          resolve('$angle, red, blue', 200, 100),
        );
      }
    });

    test('angles in other units and outside 0 to 360', () {
      final expected = resolve('90deg, red, blue', 200, 100);
      expectGradient(resolve('0.25turn, red, blue', 200, 100), expected);
      expectGradient(resolve('100grad, red, blue', 200, 100), expected);
      expectGradient(
        resolve('${math.pi / 2}rad, red, blue', 200, 100),
        expected,
      );
      expectGradient(resolve('450deg, red, blue', 200, 100), expected);
      expectGradient(resolve('-270deg, red, blue', 200, 100), expected);
    });

    test('"to top right" on a wide box depends on its shape', () {
      // The line points at right angles to the line between the top-left
      // and bottom-right corners, so those corners get the middle color.
      final gradient = resolve('to top right, red, blue', 200, 100);
      expectAlignment(gradient.begin, const Alignment(-0.4, 1.6));
      expectAlignment(gradient.end, const Alignment(0.4, -1.6));
    });

    test('"to top right" on a square box is 45deg', () {
      expectGradient(
        resolve('to top right, red, blue', 300, 300),
        resolve('45deg, red, blue', 300, 300),
      );
    });

    test('the second motivating example, 27.61deg on a 26 x 16 box', () {
      final gradient = resolve(
        'linear-gradient(27.61deg, #FF0000 23.93%, #FF6883 91.87%)',
        26,
        16,
      );
      final radians = 27.61 * math.pi / 180;
      final sin = math.sin(radians);
      final cos = math.cos(radians);
      final length = 26 * sin + 16 * cos;
      final dx = sin * length / 2;
      final dy = -cos * length / 2;
      expectAlignment(gradient.begin, Alignment(-dx / 13, -dy / 8));
      expectAlignment(gradient.end, Alignment(dx / 13, dy / 8));
      expect(gradient.stops, [closeTo(0.2393, 1e-9), closeTo(0.9187, 1e-9)]);
    });

    test('an empty box does not divide by zero', () {
      final gradient = resolve('45deg, red 10px, blue', 0, 0);
      expect(gradient.begin, isA<Alignment>());
      expect(gradient.stops!.every((stop) => stop.isFinite), isTrue);
    });
  });

  group('color stop fixup', () {
    test('px stops are measured along the gradient line', () {
      final gradient = resolve('to right, red 50px, blue 150px', 200, 100);
      expect(gradient.stops, [0.25, 0.75]);
    });

    test('% and px mixed', () {
      final gradient = resolve('to bottom, red 10%, blue 50px', 200, 100);
      expect(gradient.stops, [closeTo(0.1, 1e-12), closeTo(0.5, 1e-12)]);
    });

    test('missing positions are spread evenly', () {
      const css = 'to right, red, lime, blue 80%, white';
      final gradient = resolve(css, 100, 100);
      expect(gradient.stops, [0, 0.4, 0.8, 1]);
    });

    test('a position before an earlier one moves up to it', () {
      final gradient = resolve('to right, red 60%, blue 20%', 100, 100);
      expect(gradient.stops, [0.6, 0.6]);
    });

    test('two positions make a band of one color', () {
      final gradient = resolve('to right, red 20% 40%, blue', 100, 100);
      expect(gradient.colors, [red, red, blue]);
      expect(gradient.stops, [0.2, 0.4, 1]);
    });

    test('stops outside 0% to 100% stretch the line', () {
      final gradient = resolve('to right, red -50%, blue 150%', 100, 100);
      expectAlignment(gradient.begin, const Alignment(-2, 0));
      expectAlignment(gradient.end, const Alignment(2, 0));
      expect(gradient.stops, [0, 1]);
    });

    test('a single color paints a solid color', () {
      final gradient = resolve('red', 100, 100);
      expect(gradient.colors, [red, red]);
    });
  });

  group('blending', () {
    test('a hint at 50% changes nothing', () {
      expectGradient(
        resolve('to right, red, 50%, blue', 100, 100),
        resolve('to right, red, blue', 100, 100),
      );
    });

    test('a color hint curves the blend, as browsers draw it', () {
      final gradient = resolve('to right, red, 30%, blue', 100, 100);
      // Browsers add 9 stops: 2 before the hint and 7 from the hint on.
      expect(gradient.colors, hasLength(11));
      expect(gradient.stops![1], closeTo(0.1, 1e-12));
      expect(gradient.stops![3], closeTo(0.3, 1e-12));
      // At the hint, the colors are mixed half and half.
      expect(
        gradient.colors[3],
        isIn(const [
          Color(0xFF800080),
          Color(0xFF7F0080),
          Color(0xFF80007F),
        ]),
      );
    });

    test('a hint at a color stop makes a hard edge', () {
      final gradient = resolve('to right, red 20%, 20%, blue 80%', 100, 100);
      expect(gradient.colors, [red, blue, blue]);
      expect(gradient.stops, [0.2, 0.2, 0.8]);
    });

    test('blending into transparent keeps the color, as CSS does', () {
      final gradient = resolve('to right, red, transparent', 100, 100);
      expect(gradient.colors, hasLength(17));
      expect(gradient.colors[8], const Color(0x80FF0000));
    });
  });

  group('repeating gradients', () {
    test('repeat between the first and the last stop', () {
      final gradient = repeatingLinearGradient('to right, red, blue 20px')
          .resolve(const Size(100, 50));
      expect(gradient.tileMode, TileMode.repeated);
      expectAlignment(gradient.begin, const Alignment(-1, 0));
      expectAlignment(gradient.end, const Alignment(-0.6, 0));
      expect(gradient.stops, [0, 1]);
    });

    test('a repeat with no length paints the average color', () {
      final gradient = repeatingLinearGradient('to right, red 10px, blue 10px')
          .resolve(const Size(100, 50));
      expect(gradient.colors.toSet(), {const Color(0xFF800080)});
    });
  });

  group('the list form', () {
    test('matches the string form on any box', () {
      expectGradient(
        linearGradient(162.42, ['#FFE5C5 17.61%', '#D2B38B 50.22%'])
            .resolve(const Size(26, 16)),
        resolve('162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%', 26, 16),
      );
    });

    test('an Alignment corner is "to <corner>"', () {
      expectGradient(
        linearGradient(Alignment.topRight, ['red', 'blue'])
            .resolve(const Size(200, 100)),
        resolve('to top right, red, blue', 200, 100),
      );
    });

    test('any other Alignment runs from the opposite point, as in 1.x', () {
      final gradient = linearGradient(const Alignment(0.5, 1), ['red', 'blue'])
          .resolve(const Size(200, 100));
      expectAlignment(gradient.begin, const Alignment(-0.5, -1));
      expectAlignment(gradient.end, const Alignment(0.5, 1));
    });
  });
}
