## [2.1.0] - Unreleased

Radial gradients. Paste a CSS `radial-gradient()` as it is, and get exactly what a browser draws.

- ✨ Add `radialGradient()`, for CSS `radial-gradient()`. It returns a `CssRadialGradient`, a subclass of `RadialGradient`, and takes the arguments alone, the whole function, or a whole `background: ...;` line.
- ✨ Add `repeatingRadialGradient()`, for CSS `repeating-radial-gradient()`.
- ✨ Support the shape (`circle`, `ellipse`), the size (`closest-side`, `closest-corner`, `farthest-side`, `farthest-corner`, or lengths and percentages) and the center (`at <position>`). The size is worked out from the size of the box, as in browsers.
- 🐛 Passing a radial gradient to `linearGradient()`, or a linear one to `radialGradient()`, now says which function to use.
- 📚 Add radial gradients to the README.
- 🚨 Add radial gradients to the tests that compare with Chromium.

## [2.0.0] - 2026-12-12

Paste a CSS gradient as it is, and get exactly what a browser draws. **Angled gradients on boxes that aren't square look different from 1.x.** See "Migrating from 1.x" in the README.

- ✨ `linearGradient()` takes a CSS string, such as `linearGradient('135deg, orange, orange 60%, cyan')`. It also takes the whole `linear-gradient(...)` function, or a whole `background: ...;` line.
- ✨ Add `repeatingLinearGradient()`, for CSS `repeating-linear-gradient()`.
- ✨ Support more of CSS: angles in `deg`, `rad`, `grad` and `turn`; `to <side-or-corner>`; colors as `rgb()`, `rgba()`, `hsl()`, `hsla()`, `transparent`, `#rgba` and `#rrggbbaa`; positions in `px` and other absolute units; color hints; and the `grey` spellings and `rebeccapurple`.
- 💥 Gradients are drawn exactly as browsers draw them, using the size of the box. This changes how angled gradients and `to <corner>` look on boxes that aren't square, in the list form too. On square boxes they look the same as before.
- 💥 Colors with transparency blend as in browsers, so `red, transparent` no longer fades through gray.
- 💥 A position smaller than an earlier one now moves up to the earlier one, as in CSS.
- 💥 `linearGradient()` returns a `CssLinearGradient`, a subclass of `LinearGradient`. Two of them are equal when their CSS is the same.
- ⚡ Each CSS string is read only once and then cached, so calling `linearGradient()` in a `build` method is cheap. Addresses [#6](https://github.com/azukisiromochi/gradient_like_css/issues/6).
- 🗑️ The list form, such as `linearGradient(135, ['orange', 'cyan'])`, is deprecated. It keeps working through 2.x and prints a one-time warning in debug builds. It will be removed in 3.0.0, along with passing an `Alignment` as the first argument.
- 🐛 Errors show what is wrong and where, as a `FormatException` with the position in the text.
- 📚 Make the string form the main usage in the README, add a migration guide, and show the example images below their code at a smaller size, so they no longer squeeze the text on pub.dev.
- 💖 Add a Buy Me a Coffee link to the README, and as the sponsor link on pub.dev and GitHub.
- 🚨 Add tests that compare the gradients with the same CSS drawn by Chromium.

## [1.1.0] - 2026-12-08

Gradients look exactly the same as in 1.0.1. This release only brings the package up to date.

- ✨ Support Dart 3. The package now requires Dart 3.0 (Flutter 3.10) or newer.
- ♻️ Make this a pure Dart package. The empty Android and iOS plugin classes are removed. You don't need to change any code. After `flutter pub get`, your app just stops registering a native plugin for this package. Thanks to [@jemisgoti](https://github.com/jemisgoti) for proposing this in [#5](https://github.com/azukisiromochi/gradient_like_css/pull/5).
- ♻️ Remove the dependency on `tuple`.
- ♻️ Switch the lints to `flutter_lints`.
- 📚 Rewrite the README, the API docs and the error messages in clearer English, and add a Japanese README (`README.ja.md`).
- 📚 Update the example app so it runs on current Flutter.
- 👷 Add CI on GitHub Actions.

## [1.0.1] - 2022-05-25

- 📚 Update the version constraint shown in the README.

## [1.0.0-nullsafety.0] - 2022-05-25

- ✨ Support null safety.

## [0.5.1] - 2021-01-26

- 🐛 Fix a bug with color stops.

## [0.5.0] - 2021-01-26

- 🚨 Add unit tests.

## [0.1.0] - 2021-01-22

- 📚 Prepare for release.

## [0.0.5] - 2021-01-22

- 📚 Add the changelog.
- 📚 Add import instructions and examples to the README.
- 📚 Fix image paths in the README.

## [0.0.4] - 2021-01-22

- 📚 Add the license.

## [0.0.3] - 2021-01-22

- ♻️ Rename properties and other small changes.

## [0.0.2] - 2021-01-21

- ✨ Support the `<side-or-corner>` parameter.
  - CSS `linear-gradient` takes a `<side-or-corner>` parameter, such as `to right`. You can now do the same in Flutter.

## [0.0.1] - 2021-01-21

- 🎉 Create the Flutter plugin project.
  - [WIP] Add the `CssLike` class, the main feature of this plugin.
  - Add the `WebColor` class, which provides [X11/CSS3 colors](https://en.wikipedia.org/wiki/Web_colors#X11_color_names).
