# gradient_like_css

[English](https://github.com/azukisiromochi/gradient_like_css/blob/main/README.md) | 日本語

CSS の `linear-gradient()` と同じ感覚で、Flutter のグラデーションを書けるパッケージです。

> **2.0.0 を準備中です。** CSS のグラデーションを、そのまま貼り付けて使えるようになります。
>
> ```dart
> // 1.x
> linearGradient(135, ['orange', 'orange 60%', 'cyan']);
>
> // 2.0.0（予定）
> linearGradient('135deg, orange, orange 60%, cyan');
> ```
>
> 2.0.0 では、ボックスの大きさを使って、ブラウザとまったく同じようにグラデーションを描くようにします。そのため、正方形でないボックスに角度付きのグラデーションを使っている場合は、1.x と見た目が変わります。アップデートの際は画面を確認してください。上の配列による書き方は 2.x の間は引き続き使え、3.0.0 で廃止する予定です。詳しくは [CHANGELOG](https://github.com/azukisiromochi/gradient_like_css/blob/main/CHANGELOG.md) を見てください。

<br>

## インストール

### 1. 依存関係に追加する

パッケージの `pubspec.yaml` に次を追加します。

```yaml
dependencies:
  gradient_like_css: ^1.1.0
```

1.1.0 以降は Dart 3.0（Flutter 3.10）以上が必要です。

### 2. インストールする

コマンドラインで次を実行します。

```
$ flutter pub get
```

### 3. インポートする

Dart のコードでインポートします。

```dart
import 'package:gradient_like_css/gradient_like_css.dart';
```

<br>

## 使い方

パッケージをインポートします。

```dart
import 'package:gradient_like_css/gradient_like_css.dart';
```

`BoxDecoration` など、Flutter が `Gradient` を受け取る場所で `linearGradient()` を使います。

```dart
BoxDecoration(
  gradient: linearGradient(-225, ['#69EACB', '#EACCF8 48%', '#6654F1']),
);
```

<br>

## 例

### `linearGradient()`

#### 🎨 デフォルトの角度のグラデーション

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example1.png" align="right" height="300px">

CSS の場合:

```css
background: linear-gradient(#e66465, #9198e5);
```

Flutter の場合:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient(null, ['#e66465', '#9198e5']),
  ),
);
```

> _\*メモ: 第1引数が `null` のときは、CSS のデフォルトと同じく、上から下へ（180度）のグラデーションになります。_

<br>

#### 🎨 45度のグラデーション

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example2.png" align="right" height="300px">

CSS の場合:

```css
background: linear-gradient(45deg, red, blue);
```

Flutter の場合:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient(45, ['red', 'blue']),
  ),
);
```

> _\*メモ: 色には [X11/CSS3 の色名](https://en.wikipedia.org/wiki/Web_colors#X11_color_names) のほか、`#e66465` や `#f80` のようなカラーコードが使えます。_

<br>

#### 🎨 グラデーションラインの 60% から始まるグラデーション

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example3.png" align="right" height="300px">

CSS の場合:

```css
background: linear-gradient(135deg, orange, orange 60%, cyan);
```

Flutter の場合:

```dart
Container(
  height: 300,
  width: 300,
  decoration: BoxDecoration(
    gradient: linearGradient(135, ['orange', 'orange 60%', 'cyan']),
  ),
);
```

> _\*メモ: `'orange 60%'` のように色の後ろにパーセントを書くと、カラーストップを指定できます。_

<br>

#### 🎨 複数位置のカラーストップを持つグラデーション

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example4.png" align="right" height="300px">

CSS の場合:

```css
background: linear-gradient(to right,
     red 20%, orange 20% 40%, yellow 40% 60%, green 60% 80%, blue 80%);
```

Flutter の場合:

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

> _\*メモ: 第1引数には `Alignment` も使えます。CSS の `to <side-or-corner>` と同じ働きで、`Alignment.centerRight` は `to right` にあたります。_

<br>

### `WebColors` / `X11Colors`

`X11Colors` の値から色を使う場合:

```dart
Container(
  color: X11Colors.MediumSpringGreen.color,
);
```

`WebColors` で [X11/CSS3 の色名](https://en.wikipedia.org/wiki/Web_colors#X11_color_names) から探す場合:

```dart
Container(
  // 大文字・小文字は区別しません。
  color: WebColors.of('MediumSpringGreen').color,
);
```

<br>

## ロードマップ

- 2.0.0: CSS 文字列への対応と、ブラウザと完全に一致する描画（冒頭のお知らせを参照）
- `radialGradient()`
- `conicGradient()`（Flutter の `SweepGradient`）

<br>

## 不具合・要望

問題が起きたときは [Issue](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=bug_report.md) を立ててください。ほしい機能があれば、GitHub で [機能要望](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=feature_request.md) を出してもらえれば検討します。プルリクエストも歓迎です。
