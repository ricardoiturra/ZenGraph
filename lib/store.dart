import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'theme.dart';

/// Central application state: notes, folders, recordings and preferences.
/// Everything lives on the device; there is no network access at all.
class AppStore extends ChangeNotifier {
  static const _kNotes = 'zengraph.notes.v1';
  static const _kFolders = 'zengraph.folders.v1';
  static const _kRecordings = 'zengraph.recordings.v1';
  static const _kPlaylists = 'zengraph.playlists.v1';
  static const _kPrefs = 'zengraph.prefs.v1';

  final List<Note> notes = [];
  final List<NoteFolder> folders = [];
  final List<Recording> recordings = [];
  final List<Playlist> playlists = [];

  ThemeMode themeMode = ThemeMode.system;
  Color penColor = PaperColors.defaultInk;
  Color _darkPenColor = Colors.white;

  Color penColorFor(Brightness brightness) =>
      brightness == Brightness.dark ? _darkPenColor : penColor;

  double penWidth = 3.0;
  PaperStyle defaultPaper = PaperStyle.blank;
  bool gridView = true;

  /// Default input mode: only a stylus draws. Turning it off lets a finger
  /// draw as well; a pinch then cancels the stroke in progress.
  bool stylusOnly = true;

  /// Minimal chrome: collapse the floating editor toolbar to a pill.
  bool toolbarCollapsed = false;

  /// Playback volume, 0..1, restored when the app starts.
  double musicVolume = 0.8;
  String? practiceSound;

  bool loaded = false;

  final Random _rnd = Random();

  String newId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_rnd.nextInt(1 << 20)}';

  /// Old keys used before the ZenGraph rename. Their values are copied once,
  /// so renaming the app never loses the user's notes.
  static const _legacyKeys = <String, String>{
    'zengraph.notes.v1': 'kaligraph.notes.v1',
    'zengraph.folders.v1': 'kaligraph.folders.v1',
    'zengraph.recordings.v1': 'kaligraph.recordings.v1',
    'zengraph.playlists.v1': 'kaligraph.playlists.v1',
    'zengraph.prefs.v1': 'kaligraph.prefs.v1',
  };

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    await _migrateLegacyKeys(prefs);
    _readList(prefs.getString(_kNotes), notes, Note.fromJson);
    _readList(prefs.getString(_kFolders), folders, NoteFolder.fromJson);
    _readList(prefs.getString(_kRecordings), recordings, Recording.fromJson);
    _readList(prefs.getString(_kPlaylists), playlists, Playlist.fromJson);
    final rawPrefs = prefs.getString(_kPrefs);
    if (rawPrefs != null) {
      final m = jsonDecode(rawPrefs) as Map<String, dynamic>;
      themeMode = ThemeMode.values[(m['themeMode'] as int?) ?? 0];
      penColor = Color(
        (m['penColor'] as int?) ?? PaperColors.defaultInk.toARGB32(),
      );
      _darkPenColor = Color((m['darkPenColor'] as int?) ?? 0xFFFFFFFF);
      penWidth = (m['penWidth'] as num?)?.toDouble() ?? 3.0;
      defaultPaper = PaperStyle.values[(m['paper'] as int?) ?? 0];
      gridView = (m['gridView'] as bool?) ?? true;
      stylusOnly = (m['stylusOnly'] as bool?) ?? true;
      toolbarCollapsed = (m['toolbarCollapsed'] as bool?) ?? false;
      practiceSound = m['practiceSound'] as String?;
      musicVolume = ((m['musicVolume'] as num?)?.toDouble() ?? 0.8).clamp(
        0.0,
        1.0,
      );
    }
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    loaded = true;
    notifyListeners();
  }

  /// Copies the pre-rename (kaligraph.*) values into the new keys once.
  Future<void> _migrateLegacyKeys(SharedPreferences prefs) async {
    for (final entry in _legacyKeys.entries) {
      if (prefs.getString(entry.key) != null) continue;
      final legacy = prefs.getString(entry.value);
      if (legacy != null) await prefs.setString(entry.key, legacy);
    }
  }

  void _readList<T>(
    String? raw,
    List<T> out,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List;
      out
        ..clear()
        ..addAll(list.map((e) => fromJson(e as Map<String, dynamic>)));
    } catch (_) {
      // Corrupted payload: start from an empty collection instead of crashing.
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kNotes,
      jsonEncode(notes.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kFolders,
      jsonEncode(folders.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kRecordings,
      jsonEncode(recordings.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      _kPrefs,
      jsonEncode({
        'themeMode': themeMode.index,
        'penColor': penColor.toARGB32(),
        'darkPenColor': _darkPenColor.toARGB32(),
        'penWidth': penWidth,
        'paper': defaultPaper.index,
        'gridView': gridView,
        'stylusOnly': stylusOnly,
        'toolbarCollapsed': toolbarCollapsed,
        'musicVolume': musicVolume,
        'practiceSound': practiceSound,
      }),
    );
  }

  /// Deterministic demo content used by the screenshot harness and for a
  /// first-run showcase. It never runs unless explicitly requested.
  void seedDemo() {
    if (notes.isNotEmpty) return;
    final trabajo = addFolder('Trabajo');
    addFolder('Personal');

    Stroke line(List<List<double>> pts, int color, double width) => Stroke(
      points: [
        for (final p in pts) StrokePoint(p[0], p[1], p.length > 2 ? p[2] : 0.8),
      ],
      color: color,
      width: width,
    );

    List<List<double>> wave(double y, double amp, double step) => [
      for (var x = 70.0; x <= 700; x += step)
        [
          x,
          y + amp * ((x / step).round() % 2 == 0 ? 1 : -1),
          0.55 + (x % 30) / 100,
        ],
    ];

    final bocetos = Note(
      id: newId(),
      title: 'Bocetos de interfaz',
      folderId: trabajo.id,
      tags: const ['Diseño', 'Práctica'],
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 2)),
      pages: [
        NotePage(
          paper: PaperStyle.grid,
          strokes: [
            line(wave(180, 26, 46), 0xFF1F1F29, 4.0),
            line(wave(260, 20, 38), 0xFF2F6FED, 3.2),
            line(
              [
                [90, 340],
                [200, 300],
                [320, 360],
                [440, 305],
                [560, 350],
              ],
              0xFF8B5BD6,
              4.6,
            ),
          ],
        ),
      ],
    );

    final acta = Note(
      id: newId(),
      title: 'Reunión de producto',
      folderId: trabajo.id,
      tags: const ['Reunión', 'Producto'],
      createdAt: DateTime.now().subtract(const Duration(hours: 9)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 6)),
      pages: [
        NotePage(
          paper: PaperStyle.ruled,
          strokes: [
            line(wave(150, 12, 60), 0xFF1F1F29, 3.0),
            line(wave(210, 12, 60), 0xFF1F1F29, 3.0),
            line(wave(270, 12, 60), 0xFF1F1F29, 3.0),
            line(wave(330, 12, 60), 0xFFD93A5B, 2.6),
          ],
        ),
      ],
    );

    final firma = Note(
      id: newId(),
      title: 'Firma y trazos',
      favorite: true,
      tags: const ['Práctica'],
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
      pages: [
        NotePage(
          paper: PaperStyle.dotted,
          strokes: [
            line(
              [
                [90, 220, 0.4],
                [150, 170, 0.9],
                [210, 240, 0.7],
                [270, 160, 0.5],
                [330, 250, 0.9],
                [400, 180, 0.6],
                [460, 240, 0.4],
              ],
              0xFF1F1F29,
              5.2,
            ),
            line(
              [
                [120, 320, 0.5],
                [200, 285, 0.9],
                [280, 335, 0.6],
                [360, 290, 0.8],
                [440, 330, 0.5],
              ],
              0xFF1F1F29,
              4.0,
            ),
            line(
              [
                [170, 420, 0.6],
                [250, 380, 0.8],
                [330, 430, 0.5],
              ],
              0xFF0F766E,
              3.4,
            ),
          ],
        ),
      ],
    );

    if (playlists.isEmpty) {
      final ambiente = addPlaylist('Ambiente de trabajo');
      ambiente.trackIds.addAll(['brown_noise', 'rain', 'pink_noise']);
    }

    notes.addAll([bocetos, acta, firma]);
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _changed();
  }

  void _changed() {
    notifyListeners();
    _persist();
  }

  // ---------------------------------------------------------------- notes
  /// Automatic, keyboard-free title for a new note.
  String nextTitle() => 'Nota ${notes.length + 1}';

  Note createNote({
    String title = '',
    String body = '',
    String? folderId,
    PaperStyle? paper,
    List<NotePage>? pages,
    double zenZoom = 1.0,
  }) {
    final note = Note(
      id: newId(),
      title: title.isEmpty ? nextTitle() : title,
      folderId: folderId,
      pages: pages ?? [NotePage(text: body, paper: paper ?? defaultPaper)],
      zenZoom: zenZoom,
    );
    notes.insert(0, note);
    _changed();
    return note;
  }

  void rememberPracticeSound(String? id) {
    practiceSound = id;
    _changed();
  }

  Note? noteById(String id) {
    for (final n in notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  void touch(Note note) {
    note.updatedAt = DateTime.now();
    notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _changed();
  }

  void renameNote(Note note, String title) {
    note.title = title.trim().isEmpty ? nextTitle() : title.trim();
    _changed();
  }

  /// Replaces a note's categories, trimming blanks and ignoring case duplicates.
  void setTags(Note note, List<String> tags) {
    final seen = <String>{};
    note.tags = [
      for (final t in tags)
        if (t.trim().isNotEmpty && seen.add(t.trim().toLowerCase())) t.trim(),
    ];
    _changed();
  }

  /// Every category in use, sorted for stable chips.
  List<String> get allTags {
    final seen = <String, String>{};
    for (final n in notes) {
      for (final t in n.tags) {
        seen.putIfAbsent(t.toLowerCase(), () => t);
      }
    }
    final list = seen.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  void deleteNote(String id) {
    notes.removeWhere((n) => n.id == id);
    _changed();
  }

  void duplicateNote(Note note) {
    final copy = note.copy();
    final clone = Note(
      id: newId(),
      title: note.title.isEmpty ? 'Sin título' : '${note.title} (copia)',
      pages: copy.pages,
      folderId: note.folderId,
    );
    notes.insert(0, clone);
    _changed();
  }

  void toggleFavorite(Note note) {
    note.favorite = !note.favorite;
    _changed();
  }

  void moveToFolder(Note note, String? folderId) {
    note.folderId = folderId;
    _changed();
  }

  List<Note> notesIn(
    String? folderId, {
    bool onlyFavorites = false,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    return notes.where((n) {
      if (onlyFavorites && !n.favorite) return false;
      if (folderId != null && n.folderId != folderId) return false;
      if (q.isEmpty) return true;
      if (n.title.toLowerCase().contains(q)) return true;
      return n.pages.any((p) => p.text.toLowerCase().contains(q));
    }).toList();
  }

  // -------------------------------------------------------------- folders
  NoteFolder addFolder(String name) {
    final f = NoteFolder(
      id: newId(),
      name: name,
      color: _folderColors[folders.length % _folderColors.length],
    );
    folders.add(f);
    _changed();
    return f;
  }

  void renameFolder(NoteFolder folder, String name) {
    folder.name = name;
    _changed();
  }

  void deleteFolder(NoteFolder folder) {
    for (final n in notes) {
      if (n.folderId == folder.id) n.folderId = null;
    }
    folders.remove(folder);
    _changed();
  }

  static const _folderColors = [
    0xFF5B5BD6,
    0xFF2E9E7B,
    0xFFE0873A,
    0xFFC94F6D,
    0xFF3B82B5,
  ];

  // ----------------------------------------------------------- recordings
  void addRecording(Recording r) {
    recordings.insert(0, r);
    _changed();
  }

  void deleteRecording(String id) {
    recordings.removeWhere((r) => r.id == id);
    _changed();
  }

  void renameRecording(Recording r, String name) {
    r.name = name;
    _changed();
  }

  // ------------------------------------------------------------ playlists
  Playlist addPlaylist(String name) {
    final p = Playlist(id: newId(), name: name);
    playlists.add(p);
    _changed();
    return p;
  }

  void renamePlaylist(Playlist p, String name) {
    p.name = name;
    _changed();
  }

  void deletePlaylist(Playlist p) {
    playlists.remove(p);
    _changed();
  }

  void addTrackToPlaylist(Playlist p, String trackId) {
    if (p.trackIds.contains(trackId)) return;
    p.trackIds.add(trackId);
    _changed();
  }

  void removeTrackFromPlaylist(Playlist p, String trackId) {
    p.trackIds.remove(trackId);
    _changed();
  }

  void moveTrackInPlaylist(Playlist p, int from, int to) {
    if (from < 0 || from >= p.trackIds.length) return;
    final id = p.trackIds.removeAt(from);
    p.trackIds.insert(to.clamp(0, p.trackIds.length), id);
    _changed();
  }

  // ---------------------------------------------------------- preferences
  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _changed();
  }

  void setPen(Color color, double width, {required Brightness brightness}) {
    if (brightness == Brightness.dark) {
      _darkPenColor = color;
    } else {
      penColor = color;
    }
    penWidth = width;
    _changed();
  }

  void setDefaultPaper(PaperStyle paper) {
    defaultPaper = paper;
    _changed();
  }

  void setGridView(bool value) {
    gridView = value;
    _changed();
  }

  void setMusicVolume(double value) {
    musicVolume = value.clamp(0.0, 1.0);
    _changed();
  }

  void setToolbarCollapsed(bool value) {
    toolbarCollapsed = value;
    _changed();
  }

  void setStylusOnly(bool value) {
    stylusOnly = value;
    _changed();
  }
}
