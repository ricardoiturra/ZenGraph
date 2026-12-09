import 'dart:convert';

/// A single sampled point of an ink stroke.
class StrokePoint {
  final double x;
  final double y;

  /// Pointer pressure in the 0..1 range (1.0 when the device reports none).
  final double p;

  const StrokePoint(this.x, this.y, this.p);

  Map<String, dynamic> toJson() => {'x': x, 'y': y, 'p': p};

  factory StrokePoint.fromJson(Map<String, dynamic> j) => StrokePoint(
    (j['x'] as num).toDouble(),
    (j['y'] as num).toDouble(),
    (j['p'] as num?)?.toDouble() ?? 1.0,
  );
}

/// A vector stroke: the unit of the ink model.
class Stroke {
  final List<StrokePoint> points;
  final int color;
  final double width;
  final bool pressureSensitive;

  Stroke({
    required this.points,
    required this.color,
    required this.width,
    this.pressureSensitive = false,
  });

  Map<String, dynamic> toJson() => {
    'pts': points.map((e) => e.toJson()).toList(),
    'c': color,
    'w': width,
    if (pressureSensitive) 'pressureSensitive': true,
  };

  factory Stroke.fromJson(Map<String, dynamic> j) => Stroke(
    points: (j['pts'] as List)
        .map((e) => StrokePoint.fromJson(e as Map<String, dynamic>))
        .toList(),
    color: j['c'] as int,
    width: (j['w'] as num).toDouble(),
    pressureSensitive: j['pressureSensitive'] == true,
  );
}

/// Paper styles for a page background.
enum PaperStyle { blank, ruled, grid, dotted }

enum PracticeLayout { boxes, lines }

enum PracticeFill { model, trace, dotted, complete, alternating, gradual }

enum PracticeTextBand { model, trace, dotted, blank }

/// One page of a note: optional text plus an ink layer.
class NotePage {
  String text;
  List<Stroke> strokes;
  PaperStyle paper;
  final double? guideSize;
  final bool guideDots;
  final bool copySheet;
  final List<PracticeTextBand> textBands;
  final bool zenWord;
  final int? practiceRows;
  final int practiceColumns;
  final bool includeTraceColumn;
  final PracticeLayout practiceLayout;
  final PracticeFill practiceFill;
  final String? guidePattern;
  double guideOpacity;

  bool get isPractice => guideSize != null;

  bool get needsDottedText =>
      guidePattern == null &&
      (practiceRows == null
          ? guideDots || textBands.contains(PracticeTextBand.dotted)
          : practiceColumns >= 3);

  NotePage({
    this.text = '',
    List<Stroke>? strokes,
    this.paper = PaperStyle.blank,
    this.guideSize,
    this.guideDots = false,
    this.copySheet = false,
    this.textBands = const [],
    this.zenWord = false,
    this.practiceRows,
    this.practiceColumns = 3,
    this.includeTraceColumn = true,
    this.practiceLayout = PracticeLayout.boxes,
    this.practiceFill = PracticeFill.model,
    this.guidePattern,
    this.guideOpacity = 0.48,
  }) : strokes = strokes ?? <Stroke>[];

  Map<String, dynamic> toJson() => {
    'text': text,
    'paper': paper.index,
    if (isPractice) ...{
      'guideSize': guideSize,
      'guideDots': guideDots,
      if (copySheet) 'copySheet': true,
      if (textBands.isNotEmpty)
        'textBands': textBands.map((band) => band.name).toList(),
      if (zenWord) 'zenWord': true,
      'practiceFill': practiceFill.name,
      if (practiceRows != null) ...{
        'practiceRows': practiceRows,
        'practiceColumns': practiceColumns,
        if (!includeTraceColumn) 'includeTraceColumn': false,
        'practiceLayout': practiceLayout.name,
      },
      'guidePattern': guidePattern,
      'guideOpacity': guideOpacity,
    },
    'strokes': strokes.map((e) => e.toJson()).toList(),
  };

  factory NotePage.fromJson(Map<String, dynamic> j) => NotePage(
    text: (j['text'] as String?) ?? '',
    guideSize: (j['guideSize'] as num?)?.toDouble(),
    guideDots: j['guideDots'] == true,
    copySheet: j['copySheet'] == true,
    zenWord: j['zenWord'] == true,
    textBands: [
      for (final band in PracticeTextBand.values)
        if (j['textBands'] is List &&
            (j['textBands'] as List).contains(band.name))
          band,
    ],
    practiceRows: (j['practiceRows'] as int?)?.clamp(2, 16),
    practiceColumns: ((j['practiceColumns'] as int?) ?? 3).clamp(1, 8),
    includeTraceColumn: j['includeTraceColumn'] != false,
    practiceLayout:
        PracticeLayout.values.asNameMap()[j['practiceLayout']] ??
        PracticeLayout.boxes,
    practiceFill:
        PracticeFill.values.asNameMap()[j['practiceFill']] ??
        PracticeFill.model,
    guidePattern: j['guidePattern'] as String?,
    guideOpacity: (j['guideOpacity'] as num?)?.toDouble() ?? 0.48,
    paper: PaperStyle.values[(j['paper'] as int?) ?? 0],
    strokes: ((j['strokes'] as List?) ?? const [])
        .map((e) => Stroke.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

/// A note is an ordered set of pages.
class Note {
  final String id;
  String title;
  List<NotePage> pages;
  String? folderId;
  bool favorite;
  int practicePage;
  double zenZoom;

  bool get isPractice => pages.any((page) => page.isPractice);

  /// Free-form categories ("categorías"): one note can belong to several.
  List<String> tags;
  DateTime createdAt;
  DateTime updatedAt;

  Note({
    required this.id,
    this.title = '',
    List<NotePage>? pages,
    this.folderId,
    this.favorite = false,
    this.practicePage = 0,
    this.zenZoom = 1.0,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : pages = pages ?? [NotePage()],
       tags = tags ?? <String>[],
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  String get snippet {
    if (isPractice) return 'Caligrafía · ${pages.length} pág.';
    if (strokeCount == 0) return 'Página vacía';
    final papers = pages.map((p) => p.paper).toSet();
    final where = switch (papers.first) {
      PaperStyle.ruled => 'Rayas',
      PaperStyle.grid => 'Cuadrícula',
      PaperStyle.dotted => 'Puntos',
      PaperStyle.blank => 'Papel en blanco',
    };
    return '$strokeCount trazos · $where';
  }

  int get strokeCount => pages.fold(0, (a, p) => a + p.strokes.length);

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'pages': pages.map((e) => e.toJson()).toList(),
    'folderId': folderId,
    'favorite': favorite,
    'tags': tags,
    if (isPractice) 'practicePage': practicePage,
    if (zenZoom != 1.0) 'zenZoom': zenZoom,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id: j['id'] as String,
    title: (j['title'] as String?) ?? '',
    pages: ((j['pages'] as List?) ?? const [])
        .map((e) => NotePage.fromJson(e as Map<String, dynamic>))
        .toList(),
    folderId: j['folderId'] as String?,
    practicePage: (j['practicePage'] as int?) ?? 0,
    zenZoom: ((j['zenZoom'] as num?)?.toDouble() ?? 1.0).clamp(0.5, 1.75),
    favorite: (j['favorite'] as bool?) ?? false,
    tags: (j['tags'] as List?)?.whereType<String>().toList(),
    createdAt:
        DateTime.tryParse((j['createdAt'] as String?) ?? '') ?? DateTime.now(),
    updatedAt:
        DateTime.tryParse((j['updatedAt'] as String?) ?? '') ?? DateTime.now(),
  );

  Note copy() =>
      Note.fromJson(jsonDecode(jsonEncode(toJson())) as Map<String, dynamic>);
}

class NoteFolder {
  final String id;
  String name;
  int color;

  NoteFolder({required this.id, required this.name, this.color = 0xFF5B5BD6});

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'color': color};

  factory NoteFolder.fromJson(Map<String, dynamic> j) => NoteFolder(
    id: j['id'] as String,
    name: j['name'] as String,
    color: (j['color'] as int?) ?? 0xFF5B5BD6,
  );
}

/// A user-created playlist of built-in tracks.
class Playlist {
  Playlist({required this.id, required this.name, List<String>? trackIds})
    : trackIds = trackIds ?? <String>[];

  final String id;
  String name;
  final List<String> trackIds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'trackIds': trackIds,
  };

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
    id: j['id'] as String,
    name: j['name'] as String,
    trackIds: ((j['trackIds'] as List?) ?? const []).cast<String>(),
  );
}

class Recording {
  final String id;
  String name;
  String path;
  int durationMs;
  DateTime createdAt;

  Recording({
    required this.id,
    required this.name,
    required this.path,
    required this.durationMs,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'path': path,
    'durationMs': durationMs,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Recording.fromJson(Map<String, dynamic> j) => Recording(
    id: j['id'] as String,
    name: j['name'] as String,
    path: j['path'] as String,
    durationMs: (j['durationMs'] as int?) ?? 0,
    createdAt:
        DateTime.tryParse((j['createdAt'] as String?) ?? '') ?? DateTime.now(),
  );
}
