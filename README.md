# gradient_like_css

English | [日本語](https://github.com/azukisiromochi/gradient_like_css/blob/main/README.ja.md)

Paste a CSS `linear-gradient()` or `radial-gradient()` into Flutter, and get a gradient that looks exactly as it does in a browser, on a box of any size.

```dart
Container(
  width: 300,
  height: 300,
  decoration: BoxDecoration(
    gradient: linearGradient(
      'linear-gradient(162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%, #F1DDC3 83.52%)',
    ),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/design_tool_example.png" width="200" alt="A beige and gold gradient at 162.42 degrees">

- **Paste as it is.** The gradient from a design tool or a style sheet works without changes, even a whole `background: ...;` line.
- **Same as the browser.** Angles, `to top right`, the size of a radial gradient, `px` stops and color hints are worked out from the size of the box, as browsers do. A plain Flutter `LinearGradient` can't do this, so angled gradients on boxes that aren't square used to look stretched.
- **Clear errors.** A typo throws a `FormatException` that shows where it is.

<br>

## Installing

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  gradient_like_css: ^2.1.0
```

Then run `flutter pub get`, and import it:

```dart
import 'package:gradient_like_css/gradient_like_css.dart';
```

The package needs Dart 3.0 (Flutter 3.10) or newer.

<br>

## Usage

Use `linearGradient()` wherever Flutter takes a `Gradient`, such as a `BoxDecoration`. It returns a `CssLinearGradient`, which is a `LinearGradient`.

You can pass the CSS in any of these ways. They all give the same gradient.

```dart
linearGradient('45deg, red, blue');
linearGradient('linear-gradient(45deg, red, blue)');
linearGradient('background: linear-gradient(45deg, red, blue);');
linearGradient('background-image: linear-gradient(45deg, red, blue) !important;');
```

### What you can write

| | Examples |
| --- | --- |
| Angle | `45deg`, `0.25turn`, `1.57rad`, `100grad`. Without one, the gradient runs from top to bottom. |
| Side or corner | `to right`, `to top left`. A corner depends on the shape of the box, as in CSS. |
| Color | `orange`, `transparent`, `#f80`, `#ff8800cc`, `rgb(255 136 0 / 50%)`, `rgba(255, 136, 0, 0.5)`, `hsl(32deg 100% 50%)`, `hsla(32, 100%, 50%, 0.5)` |
| Position | `40%`, `20px`, and other absolute units such as `12pt`. Up to two for each color: `red 20% 40%`. |
| Color hint | `red, 30%, blue` makes the halfway color fall at 30%. |

Colors with transparency blend as they do in browsers, so `red, transparent` fades the red out instead of going through gray.

### Repeating gradients

Use `repeatingLinearGradient()`, or pass a `repeating-linear-gradient()` to `linearGradient()`:

```dart
repeatingLinearGradient('45deg, #fff 0px, #fff 10px, #ccc 10px, #ccc 20px');
linearGradient('repeating-linear-gradient(45deg, #fff 0px, #fff 10px, #ccc 10px, #ccc 20px)');
```

### Radial gradients

Use `radialGradient()` for a CSS `radial-gradient()`. It takes the CSS in the same ways as `linearGradient()`, and returns a `CssRadialGradient`, which is a `RadialGradient`.

```dart
radialGradient('circle at top left, #fff, #4a90e2');
radialGradient('radial-gradient(ellipse 60% 40% at 30% 50%, gold, transparent)');
repeatingRadialGradient('circle, #fff 0 10px, #ddd 10px 20px');
```

| | Examples |
| --- | --- |
| Shape | `circle` or `ellipse`. Without one, the shape is an ellipse, unless the size is one length. |
| Size | `closest-side`, `closest-corner`, `farthest-side`, `farthest-corner` (the default), one length for a circle (`circle 50px`), or two lengths or percentages for an ellipse (`ellipse 60% 40%`). |
| Center | `at center` (the default), `at top left`, `at 30% 40%`, `at right 10px bottom 20px`. |

Colors, positions and color hints work as in `linearGradient()`. Positions are measured from the center toward the right, so `100%` is the edge of the shape on that side.

### Errors

If the CSS can't be read, you get a `FormatException` that points at the problem:

```
FormatException: Unknown color "bleu". Use a color name, a hex code such as #ff8800, rgb(), rgba(), hsl() or hsla(). (at character 29)
linear-gradient(45deg, red, bleu)
                            ^
```

Conic gradients, `calc()`, and units that depend on the page, such as `em` and `vw`, are not supported yet.

### Performance

The package reads each CSS string only once and caches the result, so calling `linearGradient()` or `radialGradient()` in a `build` method is cheap. Keeping the gradient in a `final` or `static` field is still the cheapest option:

```dart
final _background = linearGradient('162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%');
```

### Getting a plain `LinearGradient`

`resolve(size)` gives the plain `LinearGradient` that paints the same on a box of that size:

```dart
final plain = linearGradient('to top right, red, blue').resolve(const Size(300, 100));
```

A `CssRadialGradient` has `resolve(size)` too, which gives a plain `RadialGradient`.

<br>

## Examples

#### 🎨 Gradient at the default angle

In CSS:

```css
background: linear-gradient(#e66465, #9198e5);
```

In Flutter:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient('#e66465, #9198e5'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example1.png" width="200" alt="A gradient from red at the top to blue at the bottom">

<br>

#### 🎨 Gradient at a 45-degree angle

In CSS:

```css
background: linear-gradient(45deg, red, blue);
```

In Flutter:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient('45deg, red, blue'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example2.png" width="200" alt="A gradient from red at the bottom left to blue at the top right">

<br>

#### 🎨 Gradient that starts at 60% of the gradient line

In CSS:

```css
background: linear-gradient(135deg, orange, orange 60%, cyan);
```

In Flutter:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient('135deg, orange, orange 60%, cyan'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example3.png" width="200" alt="Orange for most of the box, then a blend to cyan at the bottom right">

<br>

#### 🎨 Gradient with multi-position color stops

In CSS:

```css
background: linear-gradient(to right,
     red 20%, orange 20% 40%, yellow 40% 60%, green 60% 80%, blue 80%);
```

In Flutter:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient('to right, '
        'red 20%, orange 20% 40%, yellow 40% 60%, green 60% 80%, blue 80%'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example4.png" width="200" alt="Five vertical stripes: red, orange, yellow, green and blue">

<br>

## Migrating from 1.x

1.x took an angle and a list of color stops. 2.0.0 takes the CSS as one string:

| 1.x | 2.0.0 |
| --- | --- |
| `linearGradient(null, ['#e66465', '#9198e5'])` | `linearGradient('#e66465, #9198e5')` |
| `linearGradient(45, ['red', 'blue'])` | `linearGradient('45deg, red, blue')` |
| `linearGradient(135, ['orange', 'orange 60%', 'cyan'])` | `linearGradient('135deg, orange, orange 60%, cyan')` |
| `linearGradient(Alignment.centerRight, ['red', 'blue'])` | `linearGradient('to right, red, blue')` |
| `linearGradient(Alignment.topLeft, ['red', 'blue'])` | `linearGradient('to top left, red, blue')` |
| `linearGradient(const Alignment(0.5, 1), [...])` | No CSS equivalent. Use an angle, or Flutter's own `LinearGradient`. |

The list form still works in 2.x, so you can move over at your own pace. In debug builds, the first call prints a warning once. **The list form, including an `Alignment` as the first argument, will be removed in 3.0.0.**

Also check these changes when you upgrade:

- **Gradients look different on boxes that aren't square.** 1.x stretched angled gradients with the box. 2.0.0 draws them as browsers do, in both the string form and the list form. Gradients on square boxes look the same as before.

  <img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/angle_45deg_1x_vs_2x.png" width="300" alt="45deg on a 300 x 100 box: in 1.x the colors run almost straight down, in 2.0.0 they follow the 45-degree line">

- **An `Alignment` corner now means the CSS `to <corner>`.** For example, `Alignment.topRight` is `to top right`, whose angle depends on the shape of the box.
- **Positions follow the CSS rules.** A position smaller than an earlier one moves up to the earlier one, as in browsers.
- **`linearGradient()` returns a `CssLinearGradient`.** It is a `LinearGradient`, so your code keeps working. Two of them are equal when their CSS is the same. A `CssLinearGradient` is never equal to a plain `LinearGradient`.

<br>

## `WebColors` / `X11Colors`

Use a color by its `X11Colors` value:

```dart
Container(
  color: X11Colors.MediumSpringGreen.color,
);
```

Or look one up by its [X11/CSS3 color name](https://en.wikipedia.org/wiki/Web_colors#X11_color_names) with `WebColors`:

```dart
Container(
  // The name is not case-sensitive.
  color: WebColors.of('MediumSpringGreen').color,
);
```

<br>

## Roadmap

- `conicGradient()` (Flutter's `SweepGradient`)
- 3.0.0: remove the list form

<br>

## Support

If this package saves you time, you can buy me a coffee. Thank you! ☕

<a href="https://buymeacoffee.com/azukisiromochi"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" width="178" height="50"></a>

<br>

## Bugs and requests

If you run into a problem, please open an [issue](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=bug_report.md). If you'd like a feature, please open a [feature request](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=feature_request.md) on GitHub and I'll look into it. Pull requests are welcome too.
