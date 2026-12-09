---
name: zengraph
description: Maintain and release ZenGraph, the Flutter handwriting and calligraphy app for Android tablets and web. Use for ink, practice sheets, Zen mode, local notes, export, or tablet verification in this repository.
---

# ZenGraph

Read `pubspec.yaml` and the newest section of `CHANGELOG.md` for the current version. Use `README.es.md` for the product workflow. Resolve paths from the repository root.

## Where changes belong

- `lib/screens/practice_screen.dart` configures strokes, letters, imported text and Zen mode. `lib/widgets/practice_sheet.dart` renders and paginates the same sheets used in the editor and exports.
- `lib/screens/editor_screen.dart`, `lib/widgets/ink_canvas.dart` and `lib/widgets/editor_toolbar.dart` handle the canvas, stylus pressure and editor controls. Finger drawing is opt-in,
with a shortcut on the first rejected touch. The expanded toolbar offers separate pencil and eraser buttons. The collapsed toolbar toggles between them.
- `lib/models.dart` and `lib/store.dart` own local serialization. New fields must have defaults for existing notebooks. Keep Android's `com.riturra.kaligraph` application ID for in-place updates.
- `lib/util/sheet_export.dart` renders PNG and PDF with independently selectable guides, ink and paper. When exporting to the opposite paper theme, swap only white and black ink. Ink retains its colors without paper.

## Verify the affected workflow

Use the Flutter and Dart versions declared by the project and JDK 21 for Android. Run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze --no-fatal-infos` and `flutter test`. For web builds, use `flutter build web --release --no-web-resources-cdn` so rendering assets are bundled.

When asked to verify or install Android, select the intended device from `adb devices -l`. Update with `adb -s SERIAL install -r build/app/outputs/flutter-apk/app-release.apk` and launch `com.riturra.kaligraph/.MainActivity`. Verify the installed version and the changed interaction. Use demo data for public captures. Never clear app data to resolve a signing mismatch.

For a requested release, verify the build and version in `pubspec.yaml`, check the changelog and preserve the MIT license and bundled font's OFL notice. Keep local signing keys out of the repository. Identify Android APKs signed with the development key as GitHub sideload builds.
