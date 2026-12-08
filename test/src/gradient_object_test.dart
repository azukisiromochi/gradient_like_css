import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';
import 'package:gradient_like_css/src/css_like.dart';
import 'package:gradient_like_css/src/lru_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('cache', () {
    setUp(() => debugGradientCache.clear());

    test('the same text returns the same object', () {
      final a = linearGradient('45deg, red, blue');
      final b = linearGradient('45deg, red, blue');
      expect(identical(a, b), isTrue);
      expect(debugGradientCache.length, 1);
    });

    test('the list form is cached too', () {
      final a = linearGradient(45, ['red', 'blue']);
      final b = linearGradient(45, ['red', 'blue']);
      expect(identical(a, b), isTrue);
    });

    test('a repeating gradient is cached apart from a plain one', () {
      final plain = linearGradient('red, blue 20px');
      final repeating = repeatingLinearGradient('red, blue 20px');
      expect(plain.isRepeating, isFalse);
      expect(repeating.isRepeating, isTrue);
      expect(debugGradientCache.length, 2);
    });

    test('text that fails to parse is not cached', () {
      expect(() => linearGradient('reed, blue'), throwsFormatException);
      expect(debugGradientCache.length, 0);
    });

    test('keeps a bounded number of entries', () {
      for (var i = 0; i < 300; i++) {
        linearGradient('${i}deg, red, blue');
      }
      expect(debugGradientCache.length, debugGradientCache.capacity);
    });

    test('LruCache forgets the least recently used entry', () {
      final cache = LruCache<String, int>(2);
      cache.putIfAbsent('a', () => 1);
      cache.putIfAbsent('b', () => 2);
      // Using "a" makes "b" the least recently used.
      expect(cache.putIfAbsent('a', () => 99), 1);
      cache.putIfAbsent('c', () => 3);
      expect(cache.containsKey('a'), isTrue);
      expect(cache.containsKey('b'), isFalse);
      expect(cache.containsKey('c'), isTrue);
      expect(cache.length, 2);
    });
  });

  group('equality', () {
    test('equal CSS gives equal gradients', () {
      final a = linearGradient('linear-gradient(45deg, red, blue)');
      final b = linearGradient('45deg, #ff0000, rgb(0 0 255)');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('different CSS gives different gradients', () {
      expect(
        linearGradient('45deg, red, blue'),
        isNot(linearGradient('46deg, red, blue')),
      );
      expect(
        linearGradient('red, blue'),
        isNot(repeatingLinearGradient('red, blue')),
      );
    });

    test('is still a LinearGradient', () {
      expect(linearGradient('red, blue'), isA<LinearGradient>());
    });
  });

  group('scale', () {
    test('scales the opacity of every color', () {
      final scaled = linearGradient('to right, red, blue').scale(0.5);
      expect(scaled, isA<CssLinearGradient>());
      expect(
        scaled.toCss(),
        'linear-gradient(to right, #ff000080, #0000ff80)',
      );
    });
  });

  group('lerp', () {
    final a = linearGradient('to right, red, blue');
    final b = linearGradient('to top right, lime, white');

    test('at 0 and 1 gives the ends', () {
      expect(Gradient.lerp(a, b, 0), a);
      expect(Gradient.lerp(a, b, 1), b);
    });

    test('in between is worked out for the real box', () {
      final middle = Gradient.lerp(a, b, 0.5)!;
      expect(middle, isA<LinearGradient>());
      expect(middle, Gradient.lerp(a, b, 0.5));
      // It paints without throwing.
      const rect = Rect.fromLTWH(0, 0, 200, 100);
      expect(middle.createShader(rect), isA<ui.Shader>());
      // Scaling and blending again also work.
      expect(middle.scale(0.5).createShader(rect), isA<ui.Shader>());
      final again = Gradient.lerp(middle, a, 0.5)!;
      expect(again.createShader(rect), isA<ui.Shader>());
    });

    test('with a plain LinearGradient', () {
      const plain = LinearGradient(
        colors: [Color(0xFF000000), Color(0xFFFFFFFF)],
      );
      final middle = Gradient.lerp(a, plain, 0.5)!;
      const rect = Rect.fromLTWH(0, 0, 200, 100);
      expect(middle.createShader(rect), isA<ui.Shader>());
    });

    test('with nothing fades the colors', () {
      final faded = Gradient.lerp(a, null, 0.5)!;
      expect(faded, isA<CssLinearGradient>());
      expect(
        (faded as CssLinearGradient).toCss(),
        'linear-gradient(to right, #ff000080, #0000ff80)',
      );
    });
  });

  test('createShader uses the size of the box', () {
    final gradient = linearGradient('45deg, red, blue');
    const rect = Rect.fromLTWH(10, 20, 200, 100);
    expect(gradient.createShader(rect), isA<ui.Shader>());
    expect(
      gradient.resolve(rect.size).begin,
      isNot(gradient.resolve(const Size.square(100)).begin),
    );
  });

  test('toString shows the CSS', () {
    expect(
      linearGradient('45deg, red, blue').toString(),
      'CssLinearGradient(linear-gradient(45deg, #ff0000, #0000ff))',
    );
  });
}
