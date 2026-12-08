import 'package:flutter_test/flutter_test.dart';
import 'package:gradient_like_css/gradient_like_css.dart';

/// Parses [css] and writes it back as CSS, which shows what was read.
String read(String css) => linearGradient(css).toCss();

/// Matches a [FormatException] whose message contains [text] and that
/// points at [offset].
Matcher throwsFormat(String text, [int? offset]) {
  return throwsA(
    isA<FormatException>()
        .having((e) => e.message, 'message', contains(text))
        .having((e) => e.offset, 'offset', offset ?? anything),
  );
}

void main() {
  group('accepts the gradient written in different ways', () {
    const expected = 'linear-gradient(45deg, #ff0000, #0000ff)';

    test('the arguments alone', () {
      expect(read('45deg, red, blue'), expected);
    });
    test('the whole function', () {
      expect(read('linear-gradient(45deg, red, blue)'), expected);
    });
    test('the function name in any case', () {
      expect(read('Linear-Gradient(45deg, red, blue)'), expected);
    });
    test('a whole declaration', () {
      expect(read('background: linear-gradient(45deg, red, blue);'), expected);
      expect(
        read('background-image:linear-gradient(45deg, red, blue) ;'),
        expected,
      );
    });
    test('with !important', () {
      expect(
        read('background: linear-gradient(45deg, red, blue) !important;'),
        expected,
      );
    });
    test('with comments, line breaks and extra spaces', () {
      expect(
        read('/* Gradient */\n  linear-gradient( 45deg ,\n red,blue )  '),
        expected,
      );
    });
    test('the motivating example from a design tool', () {
      expect(
        read(
          'background: linear-gradient(162.42deg, #FFE5C5 17.61%, '
          '#D2B38B 50.22%, #F1DDC3 83.52%);',
        ),
        'linear-gradient(162.42deg, #ffe5c5 17.61%, #d2b38b 50.22%, '
        '#f1ddc3 83.52%)',
      );
    });
  });

  group('direction', () {
    test('defaults to top to bottom', () {
      expect(read('red, blue'), 'linear-gradient(180deg, #ff0000, #0000ff)');
    });
    test('angle units', () {
      expect(read('0.25turn, red, blue'), startsWith('linear-gradient(90deg'));
      expect(read('100grad, red, blue'), startsWith('linear-gradient(90deg'));
      expect(read('-45DEG, red, blue'), startsWith('linear-gradient(-45deg'));
      expect(read('0, red, blue'), startsWith('linear-gradient(0deg'));
    });
    test('sides and corners', () {
      expect(read('to top, red, blue'), startsWith('linear-gradient(to top,'));
      expect(read('to LEFT, red, blue'), startsWith('linear-gradient(to left'));
      expect(
        read('to right top, red, blue'),
        startsWith('linear-gradient(to top right,'),
      );
      expect(
        read('to bottom left, red, blue'),
        startsWith('linear-gradient(to bottom left,'),
      );
    });
    test('rejects bad directions', () {
      expect(() => read('45, red, blue'), throwsFormat('45deg', 0));
      expect(() => read('to, red, blue'), throwsFormat('one or two sides'));
      expect(
        () => read('to left right, red, blue'),
        throwsFormat('Unexpected "right"', 8),
      );
      expect(() => read('to up, red, blue'), throwsFormat('"up"', 3));
      expect(() => read('45px, red, blue'), throwsFormat('starts with'));
    });
  });

  group('colors', () {
    String firstColor(String css) {
      final text = read('to right, $css, black');
      return text.substring('linear-gradient(to right, '.length).split(',')[0];
    }

    test('names, in any case, with both gray spellings', () {
      expect(firstColor('MediumSpringGreen'), '#00fa9a');
      expect(firstColor('grey'), '#808080');
      expect(firstColor('darkslategrey'), '#2f4f4f');
      expect(firstColor('rebeccapurple'), '#663399');
      expect(firstColor('transparent'), '#00000000');
    });
    test('hex codes', () {
      expect(firstColor('#f80'), '#ff8800');
      expect(firstColor('#F80C'), '#ff8800cc');
      expect(firstColor('#ff8800'), '#ff8800');
      expect(firstColor('#ff880080'), '#ff880080');
    });
    test('rgb() and rgba()', () {
      expect(firstColor('rgb(255, 136, 0)'), '#ff8800');
      expect(firstColor('rgba(255, 136, 0, 0.5)'), '#ff880080');
      expect(firstColor('rgb(255 136 0)'), '#ff8800');
      expect(firstColor('rgb(255 136 0 / 50%)'), '#ff880080');
      expect(firstColor('rgb(100%, 0%, 0%)'), '#ff0000');
      expect(firstColor('RGBA(0 0 0/.25)'), '#00000040');
      expect(firstColor('rgb(300, -5, 0)'), '#ff0000');
    });
    test('hsl() and hsla()', () {
      expect(firstColor('hsl(0, 100%, 50%)'), '#ff0000');
      expect(firstColor('hsl(120deg 100% 25%)'), '#008000');
      expect(firstColor('hsla(240, 100%, 50%, 0.5)'), '#0000ff80');
      expect(firstColor('hsl(0.5turn 100% 50% / 20%)'), '#00ffff33');
    });
    test('rejects bad colors', () {
      expect(() => read('reed, blue'), throwsFormat('Unknown color "reed"', 0));
      expect(
        () => read('linear-gradient(red, #12345)'),
        throwsFormat('Bad hex color', 21),
      );
      expect(() => read('red, lab(50% 40 59)'), throwsFormat('lab()', 5));
      expect(() => read('rgb(1, 2), blue'), throwsFormat('three values'));
      expect(() => read('currentColor, blue'), throwsFormat('currentColor'));
    });
  });

  group('color stops and hints', () {
    test('positions in % and px', () {
      expect(
        read('red 10%, blue 20px'),
        'linear-gradient(180deg, #ff0000 10%, #0000ff 20px)',
      );
    });
    test('two positions', () {
      expect(
        read('red 10% 20%, blue'),
        'linear-gradient(180deg, #ff0000 10% 20%, #0000ff)',
      );
    });
    test('absolute units become px', () {
      final text = read('red 1in, blue 12pt');
      expect(text, contains('#ff0000 96px, #0000ff 16px'));
    });
    test('unitless 0', () {
      expect(read('red 0, blue'), contains('#ff0000 0px'));
    });
    test('a color hint', () {
      expect(
        read('red, 30%, blue'),
        'linear-gradient(180deg, #ff0000, 30%, #0000ff)',
      );
    });
    test('a single color', () {
      expect(read('red'), 'linear-gradient(180deg, #ff0000)');
    });
    test('rejects bad stops', () {
      expect(() => read('red 10, blue'), throwsFormat('needs a unit', 4));
      expect(() => read('red 1em, blue'), throwsFormat('"em"', 4));
      expect(() => read('red 1% 2% 3%, blue'), throwsFormat('Too many', 10));
      expect(() => read('red calc(10%), blue'), throwsFormat('calc()', 4));
      expect(() => read('30%, red, blue'), throwsFormat('starts with'));
      expect(() => read('red, blue, 30%'), throwsFormat('color hint'));
      expect(() => read('red, 30%, 40%, blue'), throwsFormat('color hint'));
      expect(() => read('45deg'), throwsFormat('at least one color'));
      expect(() => read('red, , blue'), throwsFormat('found nothing', 5));
    });
  });

  group('rejects what is not one linear gradient', () {
    test('an empty string', () {
      expect(() => read(''), throwsFormat('empty'));
      expect(() => read('background: ;'), throwsFormat('empty'));
    });
    test('other gradients', () {
      expect(
        () => read('radial-gradient(red, blue)'),
        throwsFormat('Use radialGradient()', 0),
      );
      expect(
        () => read('conic-gradient(red, blue)'),
        throwsFormat('not supported yet', 0),
      );
      expect(
        () => read('-webkit-linear-gradient(left, red, blue)'),
        throwsFormat('Vendor-prefixed'),
      );
    });
    test('more than one layer', () {
      expect(
        () => read('linear-gradient(red, blue), url(a.png)'),
        throwsFormat('after the gradient', 26),
      );
      expect(
        () => read('background: #fff linear-gradient(red, blue)'),
        throwsFormat('before the gradient', 12),
      );
    });
    test('unbalanced parentheses', () {
      expect(
        () => read('linear-gradient(red, rgb(0 0 0)'),
        throwsFormat('never closed', 15),
      );
      expect(() => read('red), blue'), throwsFormat('no matching', 3));
    });
    test('a linear-gradient() passed to repeatingLinearGradient()', () {
      expect(
        () => repeatingLinearGradient('linear-gradient(red, blue)'),
        throwsFormat('Use linearGradient()'),
      );
    });
  });

  group('repeating gradients', () {
    test('repeatingLinearGradient() with the arguments alone', () {
      final gradient = repeatingLinearGradient('red, blue 20px');
      expect(gradient.isRepeating, isTrue);
      expect(
        gradient.toCss(),
        'repeating-linear-gradient(180deg, #ff0000, #0000ff 20px)',
      );
    });
    test('linearGradient() with repeating-linear-gradient()', () {
      final gradient =
          linearGradient('repeating-linear-gradient(red, blue 20px)');
      expect(gradient.isRepeating, isTrue);
    });
    test('linearGradient() does not repeat', () {
      expect(linearGradient('red, blue').isRepeating, isFalse);
    });
  });

  test('the error message shows the text and where the problem is', () {
    try {
      linearGradient('linear-gradient(45deg, red, bleu)');
      fail('Expected a FormatException');
    } on FormatException catch (e) {
      expect(e.source, 'linear-gradient(45deg, red, bleu)');
      expect(e.offset, 28);
      expect(e.toString(), contains('^'));
    }
  });
}
