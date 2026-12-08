import 'package:flutter/material.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

void main() {
  runApp(const ExampleApp());
}

/// Shows the examples from the README, each next to the CSS it matches.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gradient_like_css',
      home: Scaffold(
        appBar: AppBar(title: const Text('gradient_like_css')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GradientSample(
              css: 'linear-gradient(#e66465, #9198e5)',
              gradient: linearGradient(null, ['#e66465', '#9198e5']),
            ),
            GradientSample(
              css: 'linear-gradient(45deg, red, blue)',
              gradient: linearGradient(45, ['red', 'blue']),
            ),
            GradientSample(
              css: 'linear-gradient(135deg, orange, orange 60%, cyan)',
              gradient: linearGradient(135, ['orange', 'orange 60%', 'cyan']),
            ),
            GradientSample(
              css: 'linear-gradient(to right, red 20%, orange 20% 40%, '
                  'yellow 40% 60%, green 60% 80%, blue 80%)',
              gradient: linearGradient(
                Alignment.centerRight,
                [
                  'red 20%',
                  'orange 20% 40%',
                  'yellow 40% 60%',
                  'green 60% 80%',
                  'blue 80%',
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A 300 x 300 box filled with [gradient], with the matching [css] below it.
class GradientSample extends StatelessWidget {
  const GradientSample({
    super.key,
    required this.css,
    required this.gradient,
  });

  /// The CSS `background` value that [gradient] matches.
  final String css;

  /// The gradient to show.
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Container(
            height: 300,
            width: 300,
            decoration: BoxDecoration(gradient: gradient),
          ),
          const SizedBox(height: 8),
          Text(css, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
