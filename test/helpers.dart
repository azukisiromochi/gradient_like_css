import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

/// Checks that [actual] paints like [expected] on a 300 x 300 box.
void expectSquare(CssLinearGradient actual, LinearGradient expected) {
  expectGradient(actual.resolve(const Size.square(300)), expected);
}

/// Checks that two plain gradients are the same, allowing for rounding.
void expectGradient(LinearGradient actual, LinearGradient expected) {
  expectAlignment(actual.begin, expected.begin, 'begin');
  expectAlignment(actual.end, expected.end, 'end');
  expect(actual.colors, expected.colors, reason: 'colors');
  final expectedStops = expected.stops!;
  expect(actual.stops, hasLength(expectedStops.length), reason: 'stops');
  for (var i = 0; i < expectedStops.length; i++) {
    expect(actual.stops![i], closeTo(expectedStops[i], 1e-9), reason: 'stop');
  }
  expect(actual.tileMode, expected.tileMode, reason: 'tileMode');
}

/// Checks that [actual] is an [Alignment] close to [expected].
void expectAlignment(
  AlignmentGeometry actual,
  AlignmentGeometry expected, [
  String reason = '',
]) {
  final a = actual as Alignment;
  final e = expected as Alignment;
  expect(a.x, closeTo(e.x, 1e-9), reason: '$reason x');
  expect(a.y, closeTo(e.y, 1e-9), reason: '$reason y');
}
