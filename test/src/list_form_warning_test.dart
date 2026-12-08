import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

void main() {
  test('the list form prints a warning once, in debug builds', () {
    final messages = <String?>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (message, {wrapWidth}) => messages.add(message);
    try {
      linearGradient(45, ['red', 'blue']);
      linearGradient(90, ['red', 'blue']);
      linearGradient('45deg, red, blue');
    } finally {
      debugPrint = originalDebugPrint;
    }
    expect(messages, hasLength(1));
    expect(messages.single, contains('removed in 3.0.0'));
  });
}
