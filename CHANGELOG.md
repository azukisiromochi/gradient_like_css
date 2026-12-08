## [1.1.0] - 2026-12-08

Gradients look exactly the same as in 1.0.1. This release only brings the package up to date.

- ✨ Support Dart 3. The package now requires Dart 3.0 (Flutter 3.10) or newer.
- ♻️ Make this a pure Dart package. The empty Android and iOS plugin classes are removed. You don't need to change any code. After `flutter pub get`, your app just stops registering a native plugin for this package. Thanks to [@jemisgoti](https://github.com/jemisgoti) for proposing this in [#5](https://github.com/azukisiromochi/gradient_like_css/pull/5).
- ♻️ Remove the dependency on `tuple`.
- ♻️ Switch the lints to `flutter_lints`.
- 📚 Rewrite the README, the API docs and the error messages in clearer English, and add a Japanese README (`README.ja.md`).
- 📚 Update the example app so it runs on current Flutter.
- 👷 Add CI on GitHub Actions.

### Coming in 2.0.0

2.0.0 is upcoming. Read this before you upgrade to it.

- ✨ `linearGradient()` will also accept a CSS string, such as `linearGradient('135deg, orange, orange 60%, cyan')`.
- 💥 Gradients will be drawn exactly as browsers draw them, using the size of the box. **Angled gradients on boxes that aren't square will look different from 1.x**, even when you keep the current list form.
- 🗑️ The current list form, such as `linearGradient(135, ['orange', 'cyan'])`, will keep working through 2.x and print a one-time warning in debug builds. It will be removed in 3.0.0, along with passing an `Alignment` as the first argument.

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
