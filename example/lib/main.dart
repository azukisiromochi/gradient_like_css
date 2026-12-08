import 'package:flutter/widgets.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

void main() {
  runApp(const ExampleApp());
}

/// Shows the examples from the README, each next to the CSS it matches.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'gradient_like_css',
      color: const Color(0xFF6654F1),
      textStyle: const TextStyle(color: Color(0xFF000000), fontSize: 14),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: _samples,
          ),
        ),
      ),
    );
  }
}

final _samples = <Widget>[
  for (final css in [
    'linear-gradient(#e66465, #9198e5)',
    'linear-gradient(45deg, red, blue)',
    'linear-gradient(135deg, orange, orange 60%, cyan)',
    'linear-gradient(to right, red 20%, orange 20% 40%, yellow 40% 60%, '
        'green 60% 80%, blue 80%)',
    'linear-gradient(162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%, '
        '#F1DDC3 83.52%)',
    'linear-gradient(to top right, rgb(255 0 128 / 80%), 30%, '
        'hsl(200 100% 50%))',
  ])
    GradientSample(css: css, gradient: linearGradient(css)),
  for (final width in [300.0, 150.0])
    GradientSample(
      css: 'repeating-linear-gradient(45deg, #fff 0px, #fff 10px, '
          '#ccc 10px, #ccc 20px)',
      gradient: repeatingLinearGradient(
        '45deg, #fff 0px, #fff 10px, #ccc 10px, #ccc 20px',
      ),
      width: width,
    ),
  for (final css in [
    'radial-gradient(#e66465, #9198e5)',
    'radial-gradient(circle at top left, #fff, #4a90e2)',
    'radial-gradient(ellipse 60% 40% at 30% 50%, gold, transparent)',
    'repeating-radial-gradient(circle, #fff 0 10px, #ddd 10px 20px)',
  ])
    GradientSample(css: css, gradient: radialGradient(css)),
];

/// A box filled with [gradient], with the matching [css] below it.
class GradientSample extends StatelessWidget {
  const GradientSample({
    super.key,
    required this.css,
    required this.gradient,
    this.width = 300,
  });

  /// The CSS `background` value that [gradient] matches.
  final String css;

  /// The gradient to show.
  final Gradient gradient;

  /// The width of the box. It is 200 pixels high.
  final double width;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Container(
            height: 200,
            width: width,
            decoration: BoxDecoration(gradient: gradient),
          ),
          const SizedBox(height: 8),
          Text(css, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
