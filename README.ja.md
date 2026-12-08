# gradient_like_css

[English](https://github.com/azukisiromochi/gradient_like_css/blob/main/README.md) | 日本語

CSS の `linear-gradient()` や `radial-gradient()` をそのまま Flutter に貼り付けると、ブラウザとまったく同じ見た目のグラデーションになるパッケージです。ボックスがどんな大きさでも同じように描けます。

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

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/design_tool_example.png" width="200" alt="162.42度のベージュとゴールドのグラデーション">

- **そのまま貼り付けられる。** デザインツールやスタイルシートのグラデーションを、書き換えずに使えます。`background: ...;` の行ごとでも大丈夫です。
- **ブラウザと同じ見た目。** 角度、`to top right`、円形グラデーションの大きさ、`px` の位置、カラーヒントを、ブラウザと同じようにボックスの大きさから計算します。Flutter の `LinearGradient` だけではこれができないため、これまでは正方形でないボックスで角度付きのグラデーションが引き伸ばされていました。
- **わかりやすいエラー。** 書き間違いがあると、その場所を示す `FormatException` を投げます。

<br>

## インストール

`pubspec.yaml` にパッケージを追加します。

```yaml
dependencies:
  gradient_like_css: ^2.1.0
```

`flutter pub get` を実行して、インポートします。

```dart
import 'package:gradient_like_css/gradient_like_css.dart';
```

Dart 3.0（Flutter 3.10）以上が必要です。

<br>

## 使い方

`BoxDecoration` など、Flutter が `Gradient` を受け取る場所で `linearGradient()` を使います。戻り値は `CssLinearGradient` で、これは `LinearGradient` の一種です。

CSS は次のどの形で渡しても、同じグラデーションになります。

```dart
linearGradient('45deg, red, blue');
linearGradient('linear-gradient(45deg, red, blue)');
linearGradient('background: linear-gradient(45deg, red, blue);');
linearGradient('background-image: linear-gradient(45deg, red, blue) !important;');
```

### 書けるもの

| | 例 |
| --- | --- |
| 角度 | `45deg`、`0.25turn`、`1.57rad`、`100grad`。省略すると上から下へのグラデーションになります。 |
| 辺・角 | `to right`、`to top left`。角の場合は、CSS と同じくボックスの形によって角度が変わります。 |
| 色 | `orange`、`transparent`、`#f80`、`#ff8800cc`、`rgb(255 136 0 / 50%)`、`rgba(255, 136, 0, 0.5)`、`hsl(32deg 100% 50%)`、`hsla(32, 100%, 50%, 0.5)` |
| 位置 | `40%`、`20px`、`12pt` などの絶対単位。1 色につき 2 つまで指定できます（`red 20% 40%`）。 |
| カラーヒント | `red, 30%, blue` と書くと、2 色のちょうど中間の色が 30% の位置に来ます。 |

透明度のある色もブラウザと同じように混ざるので、`red, transparent` は灰色を経由せずに赤がそのまま薄くなっていきます。

### 繰り返しのグラデーション

`repeatingLinearGradient()` を使うか、`linearGradient()` に `repeating-linear-gradient()` を渡します。

```dart
repeatingLinearGradient('45deg, #fff 0px, #fff 10px, #ccc 10px, #ccc 20px');
linearGradient('repeating-linear-gradient(45deg, #fff 0px, #fff 10px, #ccc 10px, #ccc 20px)');
```

### 円形グラデーション

CSS の `radial-gradient()` には `radialGradient()` を使います。CSS は `linearGradient()` と同じ形で渡せます。戻り値は `CssRadialGradient` で、これは `RadialGradient` の一種です。

```dart
radialGradient('circle at top left, #fff, #4a90e2');
radialGradient('radial-gradient(ellipse 60% 40% at 30% 50%, gold, transparent)');
repeatingRadialGradient('circle, #fff 0 10px, #ddd 10px 20px');
```

| | 例 |
| --- | --- |
| 形 | `circle`（円）または `ellipse`（楕円）。省略すると楕円になります。ただし大きさを長さ 1 つで書いたときは円です。 |
| 大きさ | `closest-side`、`closest-corner`、`farthest-side`、`farthest-corner`（省略時）。円なら長さ 1 つ（`circle 50px`）、楕円なら長さかパーセント 2 つ（`ellipse 60% 40%`）でも書けます。 |
| 中心 | `at center`（省略時）、`at top left`、`at 30% 40%`、`at right 10px bottom 20px` |

色、位置、カラーヒントは `linearGradient()` と同じです。位置は中心から右へ向かって測るので、`100%` はその方向での図形の端になります。

### エラー

CSS を読み取れないときは、問題の場所を示す `FormatException` を投げます。

```
FormatException: Unknown color "bleu". Use a color name, a hex code such as #ff8800, rgb(), rgba(), hsl() or hsla(). (at character 29)
linear-gradient(45deg, red, bleu)
                            ^
```

扇形グラデーション（conic）、`calc()`、`em` や `vw` のようにページによって大きさが変わる単位には、まだ対応していません。

### パフォーマンス

同じ CSS の文字列は一度だけ解析して結果をキャッシュするので、`build` メソッドの中で `linearGradient()` や `radialGradient()` を呼んでも負荷はほとんどありません。それでも、グラデーションを `final` や `static` のフィールドに入れておくのがいちばん軽い方法です。

```dart
final _background = linearGradient('162.42deg, #FFE5C5 17.61%, #D2B38B 50.22%');
```

### 普通の `LinearGradient` がほしいとき

`resolve(size)` を使うと、その大きさのボックスで同じ見た目になる普通の `LinearGradient` が得られます。

```dart
final plain = linearGradient('to top right, red, blue').resolve(const Size(300, 100));
```

`CssRadialGradient` にも `resolve(size)` があり、普通の `RadialGradient` が得られます。

<br>

## 例

#### 🎨 デフォルトの角度のグラデーション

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
    gradient: linearGradient('#e66465, #9198e5'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example1.png" width="200" alt="上が赤、下が青のグラデーション">

<br>

#### 🎨 45 度のグラデーション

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
    gradient: linearGradient('45deg, red, blue'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example2.png" width="200" alt="左下が赤、右上が青のグラデーション">

<br>

#### 🎨 グラデーションラインの 60% の位置から始まるグラデーション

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
    gradient: linearGradient('135deg, orange, orange 60%, cyan'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example3.png" width="200" alt="大部分がオレンジで、右下に向かってシアンになるグラデーション">

<br>

#### 🎨 複数の位置を持つカラーストップのグラデーション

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
    gradient: linearGradient('to right, '
        'red 20%, orange 20% 40%, yellow 40% 60%, green 60% 80%, blue 80%'),
  ),
);
```

<img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/CssLike_linearGradient__example4.png" width="200" alt="赤、オレンジ、黄、緑、青の 5 本の縦じま">

<br>

## 1.x からの移行

1.x では角度とカラーストップの配列を渡していました。2.0.0 では CSS を 1 つの文字列で渡します。

| 1.x | 2.0.0 |
| --- | --- |
| `linearGradient(null, ['#e66465', '#9198e5'])` | `linearGradient('#e66465, #9198e5')` |
| `linearGradient(45, ['red', 'blue'])` | `linearGradient('45deg, red, blue')` |
| `linearGradient(135, ['orange', 'orange 60%', 'cyan'])` | `linearGradient('135deg, orange, orange 60%, cyan')` |
| `linearGradient(Alignment.centerRight, ['red', 'blue'])` | `linearGradient('to right, red, blue')` |
| `linearGradient(Alignment.topLeft, ['red', 'blue'])` | `linearGradient('to top left, red, blue')` |
| `linearGradient(const Alignment(0.5, 1), [...])` | CSS に同じものはありません。角度を使うか、Flutter の `LinearGradient` を使ってください。 |

配列による書き方は 2.x の間は引き続き使えるので、自分のペースで移行できます。デバッグビルドでは、最初に呼んだときに一度だけ警告を表示します。**配列による書き方（第 1 引数に `Alignment` を渡す書き方を含む）は 3.0.0 で廃止します。**

アップデートの際は、次の変更点も確認してください。

- **正方形でないボックスでは、グラデーションの見た目が変わります。** 1.x では角度付きのグラデーションがボックスに合わせて引き伸ばされていました。2.0.0 では、文字列でも配列でも、ブラウザと同じように描きます。正方形のボックスでは、これまでと同じ見た目です。

  <img src="https://raw.githubusercontent.com/azukisiromochi/gradient_like_css/main/display/angle_45deg_1x_vs_2x.png" width="300" alt="300 x 100 のボックスに 45deg を指定した場合。1.x では色がほぼ真下に向かって変わり、2.0.0 では 45 度の線に沿って変わる">

- **`Alignment` の角は、CSS の `to <角>` の意味になりました。** たとえば `Alignment.topRight` は `to top right` と同じで、角度はボックスの形によって変わります。
- **位置は CSS のルールに従います。** 前の位置より小さい位置を指定すると、ブラウザと同じく前の位置まで引き上げられます。
- **`linearGradient()` の戻り値は `CssLinearGradient` になりました。** これは `LinearGradient` の一種なので、既存のコードはそのまま動きます。CSS が同じなら 2 つは等しいとみなされます。`CssLinearGradient` と普通の `LinearGradient` が等しくなることはありません。

<br>

## `WebColors` / `X11Colors`

`X11Colors` の値で色を使えます。

```dart
Container(
  color: X11Colors.MediumSpringGreen.color,
);
```

または、`WebColors` を使って [X11/CSS3 の色名](https://en.wikipedia.org/wiki/Web_colors#X11_color_names)から色を探せます。

```dart
Container(
  // 大文字・小文字は区別しません。
  color: WebColors.of('MediumSpringGreen').color,
);
```

<br>

## ロードマップ

- `conicGradient()`（Flutter の `SweepGradient`）
- 3.0.0: 配列による書き方の廃止

<br>

## 応援

このパッケージが役に立ったら、コーヒーを 1 杯おごってもらえるとうれしいです。☕

<a href="https://buymeacoffee.com/azukisiromochi"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me a Coffee" width="178" height="50"></a>

<br>

## 不具合・要望

不具合を見つけたら [Issue](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=bug_report.md) を作成してください。ほしい機能があれば GitHub で [機能リクエスト](https://github.com/azukisiromochi/gradient_like_css/issues/new?template=feature_request.md) を作成してもらえれば検討します。プルリクエストも歓迎です。
