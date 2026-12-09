# Contributing to ZenGraph

Thanks for taking the time to contribute. This document explains how the project is developed
and what a good contribution looks like.

## Code of Conduct

By participating you agree to follow our [Code of Conduct](CODE_OF_CONDUCT.md).

## Ways to contribute

- **Bug reports** — use the bug template and include the platform, app version and steps to
  reproduce. Screenshots or a short screen recording help a lot.
- **Feature requests** — check the roadmap in the README first; open a feature request that
  explains the user problem, not only the solution.
- **Pull requests** — small, focused changes are reviewed fastest. For anything larger than a
  bug fix, open an issue first so we can agree on the approach.
- **Translations** — the UI is currently Spanish. A localisation PR (ARB + `flutter_localizations`)
  is welcome; do not hardcode new strings outside that work.

## Development setup

```bash
flutter --version            # 3.50.2 stable is what CI uses
flutter pub get
flutter run -d chrome        # fastest feedback loop
```

Android release builds need JDK 21 (Gradle) and the Android SDK with platform 36.

## Before opening a pull request

Run everything CI runs, from the repository root:

```bash
dart format lib test
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release   # optional but recommended for native changes
```

Guidelines:

1. **Keep the layering.** Widgets in `lib/widgets`, screens in `lib/screens`, state in `store.dart`.
   Do not reach into `SharedPreferences` from a widget.
2. **Ink model is sacred.** If you change `Stroke`/`StrokePoint`, update serialisation and the
   note-card thumbnails together; old notes must keep opening.
3. **No new network dependencies.** ZenGraph is offline by design and the manifest removes
   `INTERNET`. A PR that needs networking will be rejected unless the project scope changes first.
4. **No proprietary assets.** Only add artwork, fonts or sample data that you have the right to
   redistribute (permissive licences, with attribution).
5. **Update docs.** README/README.es and CHANGELOG entries for user-visible changes.
6. **Small diffs.** Separate refactors from behaviour changes.

## Commit messages

Conventional Commits are appreciated:

```
feat(editor): add lasso selection
fix(store): keep folder assignment when duplicating a note
docs: document the demo query parameters
```

## Review process

- A maintainer reviews within a few days; ping the PR if it goes quiet for a week.
- CI must be green before merge.
- Squash merge is the default; your commit message becomes the changelog entry.

## Reporting security issues

Do **not** open a public issue. Follow [SECURITY.md](SECURITY.md).
