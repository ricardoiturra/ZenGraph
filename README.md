# ZenGraph

**ZenGraph — a local-first notebook for relaxing with handwriting and sound for Android and the web, built with Flutter.**

> Formerly *Kaligraph*. The Dart package is now `zengraph`; the Android `applicationId` stays
> `com.riturra.kaligraph` so existing installations keep their notes when updating.

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-Android%20%C2%B7%20Web-3ddc84)](#requirements)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

ZenGraph is a page-based ink notebook: every note is a stack of paper-like pages that you draw on
with a stylus. Strokes are stored as vectors with pressure, so they stay sharp when you zoom and
when you export. Practice guides are stored alongside the ink.
Nothing leaves the device: no accounts, no sync, no analytics, **no network permission at all**.

## Calligraphy practice

Open **Practice**, choose a background sound or silence, and start a stroke, letter,
or custom-text exercise. Paste text or import a UTF-8 `.txt` file up to 30,000
characters. Solid cursive appears on handwriting guidelines with a blank copy line
below each model. Set the size, turn on centerline dots or add a grid. For strokes
and letters, fill the page with boxes or ruled lines, choose 2–16 rows and 1–8
columns. The first column is the solid model, the second is a light tracing
guide, and every later column is dotted. In stroke practice, you can omit the
light guide and start dotted tracing in the second column. Custom text has its own mode selector.
Write over the model using the stylus and adjust guide visibility from the editor menu.
The notebook saves your ink and page position. In the editor menu, export an A4 PDF
with the practice guide or just your handwriting.

In **My text**, select any combination of model, light tracing, dotted tracing,
and blank writing lines. At least one guide is required. **Zen mode** centers one
word at a time using the first active guide and saves the ink and current word.
Use the word-size slider before opening the sheet or while practicing.
Stylus pressure changes the width of new ink strokes.

**Dark mode** also applies to practice sheets and Zen previews. The ink palette
includes white and keeps the chosen color. For PNG and PDF, choose whether to
include ink and guides, and select light paper, dark paper or no background.

The default pen is white in dark mode. Exporting to the opposite paper theme
switches white and black. The expanded floating toolbar has separate pen and eraser buttons. The
collapsed toolbar uses one toggle.

See the [illustrated ZenGraph guide in Spanish](docs/GUIA.md) for finger input,
light and dark themes, exercises and export options.

## Screenshots

| Light | Dark |
|:--:|:--:|
| ![Light practice home](docs/shots/public-inicio-claro.png) | ![Dark practice home](docs/shots/public-inicio-oscuro.png) |

| Stroke selection | Zen mode | Text guides |
|:--:|:--:|:--:|
| ![Stroke selection](docs/shots/practicar-selector-trazos.png) | ![Zen mode](docs/shots/modo-zen.png) | ![Text guides](docs/shots/texto-guias-superpuestas.png) |

> Español: [README.es.md](README.es.md)

## Features

| Area | What it does |
|---|---|
| Infinite canvas | Every page is an unbounded surface: two-finger zoom, hand tool to pan, grid drawn per viewport |
| Rename & organise | Rename notes, file them in folders used as subjects/topics, and tag them with categories |
| Categories | Several per note, editable in a chip dialog, filterable from the home screen |
| Multi-page notes | Unlimited pages per note, page navigation and deletion |
| Vector ink | Pressure-aware strokes, Bézier smoothing, 7 colours, selectable widths |
| Input | Stylus-only by default; enable finger drawing in Settings or the editor |
| Eraser | Removes whole strokes with a live hit radius indicator |
| Undo / redo | 60-state history per note |
| Page paper | Blank, ruled (aligned to the text grid), grid, dotted |
| Zoom & pan | Pinch from any tool (0.2×–5×), hand tool for panning, «Centrar lienzo» recentres on the ink |
| Minimal chrome | A single floating pill for tool, seven colours and overflow; it collapses to a 40 px handle and slides away while a stroke is in progress |
| Fullscreen writing | Hides the app bar and the system bars (and requests browser fullscreen on web); only the canvas, a collapsed pill and an exit button remain. Escape exits |
| Folders | Create, rename, delete, move notes between them; folder names show on the cards |
| Favourites & search | Search across titles and page text, filter by star |
| Layouts | Card grid or compact list |
| Templates | Meeting, class, journal, ideas, checklist, sketch |
| Audio | Local recording, list, playback, rename, delete |
| Background music | Eight synthesised beds/tones, looping player that keeps playing while you write; controls live in the editor pill and the volume is remembered |
| Playlists | Create, rename, delete, reorder, add tracks, play a whole list |
| Safe destructive actions | Every delete (note, page, folder, playlist, track, recording) asks for confirmation |
| Export | Page to PNG (documents dir on Android, download on web) |
| Settings | Light/dark/system theme, default paper and pen, data stats |

Deliberately **not** included: keyboard editing of notes, AI features,
handwriting/shape recognition, cloud accounts, sync, telemetry, ads.

## Android download

[Download the APK from GitHub Releases](https://github.com/ricardoiturra/ZenGraph/releases/latest).
The APK uses the development signature for sideloading. For Codex contributors, see
the [ZenGraph skill](.agents/skills/zengraph/SKILL.md).

## Requirements

- Flutter **3.50.2** (stable) with Dart 3.14.2+
- Android: `minSdk 24`, `targetSdk 36`, JDK 21 for Gradle
- Web: any evergreen Chromium/Firefox/Safari

## Getting started

```bash
git clone https://github.com/ricardoiturra/ZenGraph.git
cd ZenGraph
flutter pub get
flutter run -d chrome          # or a connected Android device
```

Build release artifacts:

```bash
flutter build apk --release    # build/app/outputs/flutter-apk/app-release.apk
flutter build web --release --no-web-resources-cdn    # build/web
```

Run the checks CI runs:

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
```

### Install on a device with adb

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -n com.riturra.kaligraph/.MainActivity
```

## Architecture

```
lib/
  main.dart                  entry point, theme wiring, bottom-navigation shell
  models.dart                Note, NotePage, Stroke, StrokePoint, NoteFolder, Recording
  store.dart                 ChangeNotifier state + JSON persistence (shared_preferences)
  theme.dart                 Material 3 theme, paper palette
  widgets/ink_canvas.dart    pointer capture, ink painter, paper painter, thumbnails
  screens/home_screen.dart   grid/list, search, filters, context menus
  screens/editor_screen.dart pages, toolbars, history, PNG export
  screens/folders_screen.dart
  screens/templates_screen.dart
  screens/audio_screen.dart  record + just_audio
  screens/settings_screen.dart
  screens/music_screen.dart  player, library and playlist list
  widgets/note_dialogs.dart  rename, categories and folder pickers
  widgets/editor_toolbar.dart floating pill: tools, colours, overflow, collapse
  screens/music_playlist_screen.dart  reorderable playlist detail
  music/library.dart         built-in track catalogue
  music/music_service.dart   single AudioPlayer: play, queue, loop, volume
  music/global.dart          app-wide service instance
  widgets/mini_player.dart   compact now-playing bar
  util/export_file.dart      platform-split PNG export (dart:io / package:web)
tool/generate_audio.dart     DSP generator for assets/audio/*.wav
```

Design notes:

- **Vector-first ink.** A stroke is a list of `(x, y, pressure)` samples; rasterisation happens
  only at paint time. The same data feeds the editor, the card thumbnails and the PNG export.
- **No drawing plugin.** `CustomPainter` + `Listener` keep the dependency surface small; `record`
  is the only plugin touching hardware, and only for the microphone.
- **Touch is not a drawing tool.** The ink layer ignores every `PointerDeviceKind.touch` event, so a
  palm resting on the glass cannot leave marks. Multi-touch cancels the in-progress stroke and is
  handed to `InteractiveViewer` for pinch zoom.
- **Plain JSON persistence.** One document per collection in `shared_preferences`; enough for a
  local notes app and trivial to inspect or migrate.
- **Offline by construction.** `AndroidManifest.xml` removes `INTERNET` and
  `ACCESS_NETWORK_STATE` with `tools:node="remove"`, so a plugin cannot silently add networking.

### Organising notes

- **Rename**: long-press a card, or tap the title inside the editor.
- **Folders as subjects**: the Carpetas tab creates topics («Cálculo», «Historia»…); any note can be
  moved from the card menu or the editor menu, and the folder name appears on the card.
- **Categories**: free-form tags such as «Examen», «Teoría», «Práctica». A note can carry several,
  the home screen shows one filter chip per category in use, and the titles on the cards list them.
- **Deleting always confirms**: the dialog names what disappears (and what does not, e.g. notes stay
  when a folder is removed) and the confirm button uses the error colour.
- **Music follows you**: the player lives in the editor pill next to the colours (toggle, long-press
  to skip, overflow for the library) and stays reachable when the pill is collapsed. Volume is
  persisted, so it is the same after a restart.

### Generated sound library

`assets/audio/*.wav` is produced by `dart run tool/generate_audio.dart`: 8-second,
22.05 kHz, 16-bit PCM loops written with a plain WAV encoder (no external samples, no
licences, no network). Tones use an integer number of cycles and noise beds are seamless,
so `LoopMode.one` never clicks.

| Track | What it is |
|---|---|
| Ruido blanco / rosa / marrón | Flat, −3 dB/oct and integrated-noise beds |
| Lluvia suave | Pink bed + slow drift + wrapped droplet transients |
| Tono 432 Hz, Tono 528 Hz | Pure sines, labelled experimental |
| Pulso 40 Hz | 400 Hz carrier amplitude-modulated at 40 Hz |
| Binaural 200/210 Hz | One carrier per ear, 10 Hz beat, headphones required |

The tonal tracks are **audio experiments, not treatments**: the UI states that they have no
scientific evidence and they are not medical claims.

### Demo / screenshot mode

Web builds accept query parameters that seed sample content — useful for design reviews and
docs, inert in production when unused:

```
/?seed=1                      # four sample notes, two folders
/?seed=1&open=1               # open note #2 in the editor
/?seed=1&tab=3                # 0 notes · 1 folders · 2 templates · 3 music · 4 settings
/?seed=1&open=0&tool=eraser   # initial tool: pen | eraser | text | hand
```

## Roadmap

- [ ] App icon and splash screen
- [ ] Media session / lock-screen controls for playback
- [ ] Nested folders
- [ ] Insert images into a page
- [ ] Lasso selection (move / copy strokes)
- [ ] Multi-page PDF export for freehand notebooks
- [ ] Localisation infrastructure (UI is currently Spanish)
- [ ] Widget and golden tests for the editor

## Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and the
[Code of Conduct](CODE_OF_CONDUCT.md) first. Security reports follow [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE) © 2026 Ricardo Iturra.

ZenGraph is an independent implementation inspired by the feature set of a commercial Android
notes app (`com.tcl.ai.note.hd`). It contains no code, assets, fonts, models or trademarks from
that application; see the analysis notes in a separate private workspace.
