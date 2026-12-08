# gradient_like_css

English | [日本語](https://github.com/azukisiromochi/gradient_like_css/blob/main/README.ja.md)

Write Flutter gradients the way you write CSS `linear-gradient()`.

> **2.0.0 is coming.** You will be able to paste a CSS gradient as it is:
>
> ```dart
> // 1.x
> linearGradient(135, ['orange', 'orange 60%', 'cyan']);
>
> // 2.0.0 (planned)
> linearGradient('135deg, orange, orange 60%, cyan');
> ```
>
> 2.0.0 will also draw gradients exactly as browsers do, using the size of the box. Angled gradients on boxes that aren't square will look different from 1.x, so check your screens when you upgrade. The list form above will keep working through 2.x and will be removed in 3.0.0. See the [CHANGELOG](https://github.com/azukisiromochi/gradient_like_css/blob/main/CHANGELOG.md) for details.

<br>

## Installing

### 1. Add the dependency

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  gradient_like_css: ^1.1.0
```

Version 1.1.0 and later need Dart 3.0 (Flutter 3.10) or newer.

### 2. Install it

Run this from the command line:

```
$ flutter pub get
```

### 3. Import it

Then import it in your Dart code:

```dart
import 'package:gradient_like_css/gradient_like_css.dart';
```

<br>

## Usage

Import the package:

```dart
import 'package:gradient_like_css/gradient_like_css.dart';
```

Then use `linearGradient()` wherever Flutter takes a `Gradient`, such as a `BoxDecoration`:

```dart
BoxDecoration(
  gradient: linearGradient(-225, ['#69EACB', '#EACCF8 48%', '#6654F1']),
);
```

<br>

## Examples

### `linearGradient()`

#### 🎨 Gradient at the default angle

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example1.png" align="right" height="300px">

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
    gradient: linearGradient(null, ['#e66465', '#9198e5']),
  ),
);
```

> _\*Note: When the first argument is `null`, the gradient runs from top to bottom (180 degrees), the same as the CSS default._

<br>

#### 🎨 Gradient at a 45-degree angle

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example2.png" align="right" height="300px">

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
    gradient: linearGradient(45, ['red', 'blue']),
  ),
);
```

> _\*Note: Colors can be [X11/CSS3 color names](https://en.wikipedia.org/wiki/Web_colors#X11_color_names) or hex codes such as `#e66465` and `#f80`._

<br>

#### 🎨 Gradient that starts at 60% of the gradient line

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example3.png" align="right" height="300px">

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
    gradient: linearGradient(135, ['orange', 'orange 60%', 'cyan']),
  ),
);
```

> _\*Note: Add a color stop by writing a percentage after the color, such as `'orange 60%'`._

<br>

#### 🎨 Gradient with multi-position color stops

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example4.png" align="right" height="300px">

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
    gradient: linearGradient(Alignment.centerRight,
      ['red 20%', 'orange 20% 40%', 'yellow 40% 60%', 'green 60% 80%', 'blue 80%']),
  ),
);
```

> _\*Note: The first argument can also be an `Alignment`, which works like CSS `to <side-or-corner>`. `Alignment.centerRight` means `to right`._

<br>

### `WebColors` / `X11Colors`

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

- 2.0.0: CSS strings, and rendering that matches browsers exactly (see the note at the top)
- `radialGradient()`
- `conicGradient()` (Flutter's `SweepGradient`)

<br>

## Bugs and requests

If you run into a problem, please open an [issue](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=bug_report.md). If you'd like a feature, please open a [feature request](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=feature_request.md) on GitHub and I'll look into it. Pull requests are welcome too.
