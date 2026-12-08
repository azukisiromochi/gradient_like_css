// Compares gradients painted by this package with the same CSS painted by
// a browser.
//
// CI renders each case in test/browser_compare/cases.json with headless
// Chromium (see tool/browser_compare), and passes the folder of results in
// the CHROME_RENDERS environment variable. Without it, these tests are
// skipped.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

/// The most the average pixel may differ, in 0 to 255 color levels.
const maxMeanDifference = 1.5;

/// A pixel differs a lot if one of its channels is off by more than this.
const bigDifference = 12;

/// The share of pixels that may differ a lot, for edges between stops.
const maxBigDifferenceShare = 0.01;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final rendersPath = Platform.environment['CHROME_RENDERS'];
  final skip = rendersPath == null
      ? 'Set CHROME_RENDERS to a folder of Chromium renders to run this.'
      : null;
  final json = File('test/browser_compare/cases.json').readAsStringSync();
  final cases = (jsonDecode(json) as List).cast<Map<String, dynamic>>();

  for (final testCase in cases) {
    final name = testCase['name'] as String;
    final css = testCase['css'] as String;
    final width = testCase['width'] as int;
    final height = testCase['height'] as int;

    test('$name: $css on a $width x $height box', () async {
      final expected = File('$rendersPath/$name.rgba').readAsBytesSync();
      final actual = await _paint(_gradient(css), width, height);
      final result = _compare(expected, actual);
      // ignore: avoid_print
      print('::notice title=Browser comparison $name::$result');
      expect(
        result.mean,
        lessThanOrEqualTo(maxMeanDifference),
        reason: '$name differs from Chromium: $result',
      );
      expect(
        result.bigShare,
        lessThanOrEqualTo(maxBigDifferenceShare),
        reason: '$name differs from Chromium: $result',
      );
    }, skip: skip);
  }
}

/// Reads [css] with the function for its kind of gradient.
Gradient _gradient(String css) {
  if (css.contains('radial-gradient(')) {
    return radialGradient(css);
  }
  return linearGradient(css);
}

/// Paints [gradient] on a white box, as the browser page does.
Future<Uint8List> _paint(Gradient gradient, int width, int height) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final rect = Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  canvas
    ..drawRect(rect, Paint()..color = const Color(0xFFFFFFFF))
    ..drawRect(rect, Paint()..shader = gradient.createShader(rect));
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  return data!.buffer.asUint8List();
}

class _Result {
  _Result(this.mean, this.max, this.bigShare);

  final double mean;
  final int max;
  final double bigShare;

  @override
  String toString() {
    final meanText = mean.toStringAsFixed(3);
    final bigText = (bigShare * 100).toStringAsFixed(2);
    return 'mean $meanText, max $max, '
        '$bigText% of pixels off by more than $bigDifference';
  }
}

_Result _compare(Uint8List expected, Uint8List actual) {
  expect(actual.length, expected.length, reason: 'image size');
  var total = 0;
  var max = 0;
  var big = 0;
  final pixels = expected.length ~/ 4;
  for (var i = 0; i < pixels; i++) {
    var pixelMax = 0;
    for (var channel = 0; channel < 3; channel++) {
      final index = i * 4 + channel;
      pixelMax = math.max(pixelMax, (expected[index] - actual[index]).abs());
    }
    total += pixelMax;
    max = math.max(max, pixelMax);
    if (pixelMax > bigDifference) {
      big++;
    }
  }
  return _Result(total / pixels, max, big / pixels);
}
