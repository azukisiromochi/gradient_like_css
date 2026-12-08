import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css_example/main.dart';

void main() {
  testWidgets('shows a box for each example gradient', (tester) async {
    await tester.pumpWidget(const ExampleApp());

    expect(find.byType(GradientSample), findsWidgets);
    expect(
      find.text('linear-gradient(#e66465, #9198e5)'),
      findsOneWidget,
    );
  });
}
