# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Planned

- Splash screen
- Images inside a page
- Lasso selection
- Multi-page PDF export for freehand notebooks
- Localisation infrastructure

## [1.11.0] - 2026-12-09

### Added

- Added a public user guide and a repository skill for maintaining and
  validating the Flutter app.
- Finger drawing is discoverable in Settings and the editor. The first
  rejected touch offers a shortcut to enable it.

### Changed

- Refined the practice home in both themes, with a cursive specimen and
  dedicated cards for exercises. The home uses two columns on wide screens.

## [1.10.6] - 2026-12-09

### Changed

- Light and dark themes remember separate pen colors. Dark mode starts with
  white ink by default.
- The expanded toolbar has separate pen and eraser buttons. The collapsed
  toolbar has a single toggle.

## [1.10.5] - 2026-12-09

### Changed

- Dark mode defaults to a white pen. Exports that use the opposite paper
  theme switch white and black ink and retain the other ink colors.
- The floating toolbar has one quick toggle for pen and eraser, including
  when the toolbar is collapsed.

## [1.10.4] - 2026-12-09

### Added

- Added white to the pen colors.
- PNG and PDF exports can include or omit ink, guides and paper independently.
  With paper enabled, choose a light or dark background.

### Changed

- Restored the original dark theme and display ink in the chosen color.
  Exported ink retains that same color.

## [1.10.3] - 2026-12-09

### Changed

- Dark mode uses the RGB negative of the light palette on screen. PNG and PDF
  exports retain the stored light palette and white paper.

## [1.10.2] - 2026-12-09

### Changed

- Dark mode covers the practice canvas, notebook thumbnails, and Zen preview.
  On-screen guide and ink colors adapt for legibility. Printable exports keep
  their light paper and original ink colors.

## [1.10.1] - 2026-12-09

### Changed

- Stroke worksheets make the solid model and dotted tracing mandatory and let
  you include or omit the light tracing column.

## [1.10.0] - 2026-12-09

### Added

- **Zen mode** shows one centered word at a time with previous and next buttons.
  Ink and progress are saved separately for each word. A size slider is available
  before starting and in the editor.
- Custom text supports independent checkboxes for model, light tracing, dotted
  tracing and blank writing lines, in that order. At least one guide is required.

### Changed

- New stylus strokes vary in width with the pen pressure, in the editor and in
  exports. Earlier strokes keep their original appearance.

## [1.9.4] - 2026-12-09

### Added

- Stroke selection cards show the shape above its name.

### Changed

- Configurable stroke and letter sheets use the model in the first column,
  the light guide in the second, and dotted guides in every later column.
  Custom text retains its own mode selector.

## [1.9.3] - 2026-12-09

### Changed

- New exercises use three display modes: solid model, light tracing and
  dotted tracing. The same modes are available for custom text and PDF export.
- Custom text previews render after a short pause in typing.

## [1.9.2] - 2026-12-09

### Added

- Full-page stroke and letter exercises with 2–16 rows and 1–8 columns.
  Choose boxes or ruled lines and repeat the model, alternate with free
  spaces, or use model, trace and copy in sequence.

### Changed

- Custom text pages include only the provided content and its copy lines,
  with no extra material after the text.

## [1.9.1] - 2026-12-09

### Changed

- New text and letter exercises default to continuous cursive on handwriting
  guidelines, with a blank copy line directly under each model.
- New stroke exercises use boxes for the model, a lighter trace and a free copy.
  Added circles, squares and triangles. Existing sheets retain their layout.

## [1.9.0] - 2026-12-09

### Added

- **Practice** opens with handwriting exercises, letter drills and text pasted or
  imported from UTF-8 files. The local cursive font supports solid models, centerline
  tracing dots, three sizes, an optional grid and adjustable guide opacity.
- Reopen a practice notebook at the last page. Export an A4 PDF with the guide or
  handwritten ink across all practice pages.
- Added the ZenGraph icon for Android and web.

### Changed

- Sound selection, volume and playlists are accessible from Practice and the editor.
  The current sound continues across pages, and the last sound is remembered.
- The main destinations are Practice, Notebooks and Settings. Notes, folders, paper
  templates and recordings remain accessible through Notebooks.
- Improved the toolbar layout on narrow screens and flush pending edits when leaving
  the editor.

## [1.8.0] - 2026-12-09

### Changed

- **Renamed to ZenGraph.** Dart package `kaligraph` → `zengraph`, app label, window title, web
  manifest, export filenames, About screen and documentation. The Android `applicationId` remains
  `com.riturra.kaligraph` on purpose: changing it would install a separate app and orphan existing
  notes.
- Preferences moved from `kaligraph.*` to `zengraph.*` keys with a **one-time migration** that
  copies the previous values, so notes, folders, playlists, recordings and settings survive the
  rename.

## [1.7.0] - 2026-12-09

### Added

- **Fullscreen writing mode**: hides the app bar and switches Android to sticky immersive (status
  and navigation bars) while the web build also requests the browser Fullscreen API. The pill
  collapses to its handle automatically and a floating exit button (plus Escape) brings everything
  back, restoring the previous pill state. Leaving the editor always restores the system chrome.
- Fullscreen is reachable from the app bar and from the pill's overflow menu.

### Changed

- The app bar lost its music button: playback now lives only in the editor pill, which gives the
  note title room again.

## [1.6.0] - 2026-12-09

### Added

- **Confirmation for every destructive action**: deleting a note (card menu and editor menu), a page,
  a folder, a playlist, a track inside a playlist, or a recording now opens a dialog that names the
  consequence, uses the error colour for the confirm button and focuses Cancel by default.
- **Music controls inside the editor pill**, next to the colours: play/pause (long-press to skip),
  with the library behind the overflow; the collapsed pill keeps pause and next-track visible.
- **Persistent volume**: `musicVolume` is stored with the other preferences and applied to the player
  on startup.

### Changed

- The editor no longer renders the separate mini player; the pill is the single music surface while
  writing (the mini player still appears on the home tabs).
- Tool and swatch sizes trimmed so the music control fits in one row on a 390 px screen.

## [1.5.0] - 2026-12-09

### Changed — editor chrome redesign

- The two-row full-width toolbar is gone. Tools, six colours and an overflow menu now live in a
  **single floating pill** (max 560 px, centred) over an unobstructed canvas.
- The pill **collapses to a 40 px handle** (colour dot + active tool + page) and the state is
  remembered across sessions.
- The chrome **slides away while a stroke is in progress** and returns on pointer-up, so nothing
  covers the ink.
- Thickness moved from an always-visible slider to four presets with size samples in the overflow
  menu, next to stylus-only, paper, pages and re-centre.
- Palette trimmed to six deliberate colours; the app bar keeps music, undo/redo and the note menu.

## [1.4.0] - 2026-12-09

### Added

- **Infinite canvas.** Pages are no longer fixed sheets: strokes live in world coordinates on a
  24 000-unit surface with 0.2×–5× zoom, the guide grid is drawn per viewport, and «Centrar
  lienzo» re-centres on the ink bounding box.
- **Rename notes** from the card menu or by tapping the title in the editor.
- **Folders as subjects**: folder names appear on cards, notes can be moved from the card menu or
  the editor menu, and the folder note list opens the editor.
- **Categories (tags)**: several per note, edited in a chip dialog with suggestions from tags
  already in use, shown on cards and offered as home-screen filters.
- Images exported from a page now crop to the ink bounding box instead of the viewport.

### Changed

- **Stylus-only is configurable again** (default on): the toolbar chip and Settings switch let a
  finger draw when you want it. Pinch is safe in both modes — two pointers cancel the stroke in
  progress and hand the gesture to the zoom view.
- Search now also matches categories.

## [1.3.0] - 2026-12-09

### Fixed

- **Finger and palm input could draw.** Pointer events of kind `touch` are now discarded before any
  stroke starts, so a hand resting on the glass cannot leave marks, and pinching to zoom no longer
  paints two accidental lines.

### Changed

- **Stylus-only is no longer a toggle.** The toolbar chip and the Settings switch are gone: drawing
  with a stylus (or a mouse on desktop) is the only option.
- **Pinch zoom works with every tool.** Two-finger gestures are handed to the page's
  `InteractiveViewer`; the hand tool is only needed to pan. Changing pages or using
  «Restablecer zoom» in the page menu returns to 1×.
- Multi-touch cancels the in-progress stroke instead of leaving a partial line.
- A one-time snackbar explains the rule the first time a finger touches the canvas.

## [1.2.0] - 2026-12-09

### Added

- **Background music player.** A single `AudioPlayer` service keeps playing across screens and
  while the user writes; a compact mini player sits above the navigation bar and above the
  editor toolbar, and the editor has a music sheet for quick track switching.
- **Playlists.** Create, rename, delete, reorder (drag), add/remove tracks and play a whole list,
  persisted with the rest of the app state.
- **Generated sound library** (8 tracks, 3.1 MB): white, pink and brown noise, soft rain,
  432 Hz and 528 Hz tones, a 40 Hz amplitude-modulated pulse and a 200/210 Hz binaural beat.
- `tool/generate_audio.dart`, a dependency-free DSP generator that writes the WAV assets, so the
  library is reproducible instead of vendored audio.
- Honest in-app disclaimer: the tonal tracks are audio experiments without scientific evidence.

## [1.1.0] - 2026-12-09

### Changed

- **Ink-only editor.** The per-page text field, the text tool and every keyboard path are gone;
  pages now hold strokes and a paper style, and the note title is generated automatically
  (`Nota 1`, `Nota 2`, …).
- **Higher contrast UI.** Saturated indigo fills for primary actions, darker text tokens, white
  cards with visible borders and stronger selected states (chips, segmented buttons, tool buttons).
- Templates no longer inject body text; they set the paper style and title.
- Toolbar condensed so it no longer overflows on phones: page add/delete/paper moved into a menu.
- Note thumbnails centre the drawing and show ink-only metadata (`N trazos · Cuadrícula`).

### Added

- **Stylus-only mode** (default on): the canvas ignores finger and palm input and only accepts a
  stylus or mouse. Toggle from the editor chip or Settings → Tinta.
- Empty-page hint that adapts to the stylus-only state.

## [1.0.0] - 2026-12-09

First public release.

### Added

- Multi-page notes with per-page text and ink layers
- Vector ink engine: pressure-aware strokes, Bézier smoothing, seven colours, adjustable width
- Stroke eraser with live hit radius, undo/redo history (60 states per note)
- Paper styles: blank, ruled (aligned to the text grid), grid, dotted
- Hand tool for pan and pinch zoom up to 4×
- Folders with create/rename/delete and note reassignment
- Favourites, full-text search, grid and list layouts
- Six note templates (meeting, class, journal, ideas, checklist, sketch)
- Local audio recording with playback, rename and delete
- Page export to PNG (documents directory on Android, browser download on web)
- Settings: theme, default paper, pen colour/width, data statistics
- Tablet layout: page and toolbars constrained to 900 dp and centred
- Offline guarantee: `INTERNET` and `ACCESS_NETWORK_STATE` removed from the merged manifest
- GitHub Actions CI: format check, analysis, tests, APK and web builds
- MIT licence, contributing guide, code of conduct and security policy

### Known limitations

- UI strings are Spanish only
- No handwriting or shape recognition
- No AI features, cloud sync or accounts
