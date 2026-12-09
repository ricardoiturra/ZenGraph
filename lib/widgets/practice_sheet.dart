import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

const practiceSize = Size(595.28, 841.89);
const practiceMargin = 44.0;

TextStyle practiceStyle(double size, Color color) => TextStyle(
  fontFamily: 'Caligrafia',
  fontWeight: FontWeight.w300,
  fontSize: size,
  height: 1.8,
  color: color,
);

TextPainter _line(String text, double size, Color color) => TextPainter(
  text: TextSpan(text: text, style: practiceStyle(size, color)),
  textDirection: TextDirection.ltr,
)..layout();

List<NotePage> paginatePractice(
  String text,
  double size, {
  required bool dotted,
  required PaperStyle paper,
  bool copySheet = true,
  PracticeFill practiceFill = PracticeFill.model,
  Set<PracticeTextBand> textBands = const {},
}) {
  final bands = PracticeTextBand.values
      .where(textBands.contains)
      .toList(growable: false);
  if (bands.isNotEmpty &&
      bands.every((band) => band == PracticeTextBand.blank)) {
    throw ArgumentError('Se requiere al menos una guía.');
  }
  final painter = TextPainter(textDirection: TextDirection.ltr);
  final maxWidth =
      practiceSize.width - practiceMargin * 2 - (copySheet ? 16 : 0);
  final lines = <String>[];
  for (final paragraph
      in text.replaceAll(RegExp(r'\r\n?'), '\n').trimRight().split('\n')) {
    painter.text = TextSpan(
      text: paragraph.replaceAll('\t', '    ').isEmpty
          ? ' '
          : paragraph.replaceAll('\t', '    '),
      style: practiceStyle(size, Colors.black),
    );
    painter.layout(maxWidth: maxWidth);
    final source = painter.text!.toPlainText();
    var start = 0;
    while (start < source.length) {
      final range = painter.getLineBoundary(TextPosition(offset: start));
      final end = range.end;
      if (end <= start) break;
      lines.add(source.substring(start, end).trimRight());
      start = end;
    }
  }
  painter.dispose();
  final rows =
      ((practiceSize.height - 2 * practiceMargin) /
              (size *
                  1.8 *
                  (bands.isEmpty ? (copySheet ? 2 : 1) : bands.length)))
          .floor();
  return [
    for (var index = 0; index < lines.length; index += rows)
      NotePage(
        text: lines.skip(index).take(rows).join('\n'),
        guideSize: size,
        guideDots: dotted,
        textBands: bands,
        copySheet: copySheet,
        practiceFill: practiceFill,
        guideOpacity: practiceFill == PracticeFill.trace
            ? 0.34
            : copySheet
            ? 0.88
            : 0.48,
        paper: paper,
      ),
  ];
}

List<NotePage> zenPractice(String text, double size, PracticeTextBand band) {
  if (band == PracticeTextBand.blank) {
    throw ArgumentError('Modo Zen requiere una guía.');
  }
  return [
    for (final match in RegExp(r'\S+', unicode: true).allMatches(text))
      NotePage(
        text: match.group(0)!,
        guideSize: size * 2,
        textBands: [band],
        zenWord: true,
        copySheet: true,
        guideOpacity: 0.88,
      ),
  ];
}

class PracticeSheet extends StatefulWidget {
  const PracticeSheet({super.key, required this.page, this.zenPreviewZoom});

  final NotePage page;
  final double? zenPreviewZoom;

  @override
  State<PracticeSheet> createState() => _PracticeSheetState();
}

class _PracticeSheetState extends State<PracticeSheet> {
  (String, double, bool)? _source;
  Future<List<List<Offset>>>? _points;

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final source = (page.text, page.guideSize!, page.needsDottedText);
    if (source != _source) {
      _source = source;
      _points = page.needsDottedText ? practicePoints(page) : null;
    }
    return FutureBuilder(
      future: _points,
      builder: (context, snapshot) => RepaintBoundary(
        child: CustomPaint(
          size: practiceSize,
          painter: _SheetPainter(
            page,
            widget.zenPreviewZoom,
            Theme.of(context).brightness == Brightness.dark,
            snapshot.connectionState == ConnectionState.done
                ? snapshot.data
                : null,
          ),
        ),
      ),
    );
  }
}

class _SheetPainter extends CustomPainter {
  _SheetPainter(this.page, this.zenPreviewZoom, this.dark, this.points)
    : opacity = page.guideOpacity,
      paper = page.paper;

  final NotePage page;
  final List<List<Offset>>? points;
  final double? zenPreviewZoom;
  final bool dark;
  final double opacity;
  final PaperStyle paper;

  @override
  void paint(Canvas canvas, Size size) {
    final zoom = zenPreviewZoom;
    if (zoom == null) {
      paintPracticeSheet(canvas, page, points: points, dark: dark);
      return;
    }
    final scale = size.width / practiceSize.width * zoom;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(PaperColors.practiceSheet(dark), BlendMode.src);
    canvas.translate(
      (size.width - practiceSize.width * scale) / 2,
      (size.height - practiceSize.height * scale) / 2,
    );
    canvas.scale(scale);
    paintPracticeSheet(canvas, page, points: points, dark: dark);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.page != page ||
      old.points != points ||
      old.zenPreviewZoom != zenPreviewZoom ||
      old.dark != dark ||
      old.opacity != opacity ||
      old.paper != paper;
}

class ZenSizeSlider extends StatelessWidget {
  const ZenSizeSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('Tamaño de palabra · ${(value * 100).round()} %'),
      Slider(
        value: value,
        min: 0.5,
        max: 1.75,
        divisions: 25,
        label: '${(value * 100).round()} %',
        semanticFormatterCallback: (scale) =>
            'Tamaño de palabra ${(scale * 100).round()} por ciento',
        onChanged: onChanged,
      ),
    ],
  );
}

void paintPracticeSheet(
  Canvas canvas,
  NotePage page, {
  List<List<Offset>>? points,
  bool includeBackground = true,
  bool includeGuide = true,
  bool dark = false,
}) {
  if (includeBackground) {
    canvas.drawRect(
      Offset.zero & practiceSize,
      Paint()..color = PaperColors.practiceSheet(dark),
    );
  }
  if (includeGuide && page.paper != PaperStyle.blank) {
    final paint = Paint()
      ..color = PaperColors.practiceGrid(dark)
      ..strokeWidth = 0.65;
    const spacing = 20.0;
    for (var y = spacing; y < practiceSize.height; y += spacing) {
      if (page.paper == PaperStyle.dotted) {
        for (var x = spacing; x < practiceSize.width; x += spacing) {
          canvas.drawCircle(Offset(x, y), 0.8, paint);
        }
      } else {
        canvas.drawLine(Offset(0, y), Offset(practiceSize.width, y), paint);
      }
    }
    if (page.paper == PaperStyle.grid) {
      for (var x = spacing; x < practiceSize.width; x += spacing) {
        canvas.drawLine(Offset(x, 0), Offset(x, practiceSize.height), paint);
      }
    }
  }
  if (!includeGuide) return;
  final opacity = page.guideOpacity.clamp(0.0, 1.0);
  if (opacity == 0) return;
  final color = PaperColors.practiceGuide(dark).withValues(alpha: opacity);
  final frameColor = PaperColors.practiceFrame(dark);
  final size = page.guideSize!;
  final pattern = practicePatterns[page.guidePattern];
  if (page.practiceRows != null) {
    _paintRepeatedStudy(
      canvas,
      page,
      color,
      frameColor,
      pattern: pattern,
      points: points?.firstOrNull,
    );
    return;
  }
  if (pattern != null) {
    if (page.copySheet) {
      _paintPatternStudy(canvas, pattern, color, frameColor);
      return;
    }
    for (var row = 0; row < 3; row++) {
      for (var column = 0; column < 3; column++) {
        canvas.save();
        canvas.translate(practiceMargin + column * 169, 56 + row * 107);
        final paint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.7
          ..strokeCap = StrokeCap.round;
        if (row == 0 && column == 0) {
          canvas.drawPath(pattern, paint);
        } else {
          final dotPaint = Paint()..color = color;
          for (final metric in pattern.computeMetrics()) {
            for (var at = 0.0; at < metric.length; at += 6) {
              canvas.drawCircle(
                metric.getTangentForOffset(at)!.position,
                1.2,
                dotPaint,
              );
            }
          }
        }
        canvas.restore();
      }
    }
    return;
  }
  if (page.textBands.isNotEmpty) {
    if (page.zenWord) {
      _paintZenWord(canvas, page, color, points?.firstOrNull);
    } else {
      _paintTextBands(canvas, page, color, frameColor, points);
    }
    return;
  }
  final rows = page.text.split('\n');
  final step = size * 1.8;
  final left = practiceMargin + (page.copySheet ? 8 : 0);
  if (page.copySheet) {
    final sample = _line('a', size, color);
    final baseline = sample.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    sample.dispose();
    for (var row = 0; row < rows.length * 2; row++) {
      _paintCopyRule(
        canvas,
        practiceMargin + row * step + baseline,
        size,
        opacity,
        frameColor,
      );
    }
  }
  final dotPaint = Paint()..color = color;
  for (var row = 0; row < rows.length; row++) {
    final top = practiceMargin + row * step * (page.copySheet ? 2 : 1);
    if (page.guideDots && points != null) {
      for (final point in points[row]) {
        canvas.drawCircle(point + Offset(left, top), size * 0.027, dotPaint);
      }
    } else {
      final painter = _line(rows[row], size, color);
      painter.paint(canvas, Offset(left, top));
      painter.dispose();
    }
  }
}

void _paintTextBands(
  Canvas canvas,
  NotePage page,
  Color color,
  Color frameColor,
  List<List<Offset>>? points,
) {
  final size = page.guideSize!;
  final sample = _line('a', size, color);
  final baseline = sample.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  sample.dispose();
  final rows = page.text.split('\n');
  var top = practiceMargin;
  for (final (index, text) in rows.indexed) {
    for (final band in page.textBands) {
      _paintCopyRule(canvas, top + baseline, size, color.a, frameColor);
      _paintBand(
        canvas,
        text,
        size,
        band,
        color,
        Offset(practiceMargin + 8, top),
        points?[index],
      );
      top += size * 1.8;
    }
  }
}

void _paintZenWord(
  Canvas canvas,
  NotePage page,
  Color color,
  List<Offset>? points,
) {
  final size = page.guideSize!;
  final sample = _line(page.text, size, color);
  final wordSize = sample.size;
  sample.dispose();
  final scale = math.min(
    1.0,
    (practiceSize.width - 2 * practiceMargin) / math.max(1, wordSize.width),
  );
  canvas.save();
  canvas.translate(
    (practiceSize.width - wordSize.width * scale) / 2,
    (practiceSize.height - wordSize.height * scale) / 2,
  );
  canvas.scale(scale);
  _paintBand(
    canvas,
    page.text,
    size,
    page.textBands.first,
    color,
    Offset.zero,
    points,
  );
  canvas.restore();
}

void _paintBand(
  Canvas canvas,
  String text,
  double size,
  PracticeTextBand band,
  Color color,
  Offset offset,
  List<Offset>? points,
) {
  switch (band) {
    case PracticeTextBand.blank:
      return;
    case PracticeTextBand.dotted:
      if (points == null) return;
      final paint = Paint()..color = color;
      for (final point in points) {
        canvas.drawCircle(offset + point, size * 0.027, paint);
      }
    case PracticeTextBand.model:
    case PracticeTextBand.trace:
      final ink = band == PracticeTextBand.trace
          ? color.withValues(alpha: color.a * 0.40)
          : color;
      final painter = _line(text, size, ink);
      painter.paint(canvas, offset);
      painter.dispose();
  }
}

void _paintCopyRule(
  Canvas canvas,
  double baseline,
  double size,
  double opacity,
  Color lineColor,
) {
  final right = practiceSize.width - practiceMargin;
  final frame = Paint()
    ..color = lineColor.withValues(alpha: opacity * 0.49)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.7;
  canvas.drawRect(
    Rect.fromLTRB(
      practiceMargin,
      baseline - size * 1.04,
      right,
      baseline + size * 0.54,
    ),
    frame,
  );
  final midline = Paint()
    ..color = lineColor.withValues(alpha: opacity * 0.5)
    ..strokeWidth = 0.65;
  for (var x = practiceMargin + 1; x < right - 1; x += 5) {
    final y = baseline - size * 0.51;
    canvas.drawLine(Offset(x, y), Offset(x + 2.5, y), midline);
  }
  canvas.drawLine(
    Offset(practiceMargin, baseline),
    Offset(right, baseline),
    midline,
  );
}

void _paintPatternStudy(
  Canvas canvas,
  Path pattern,
  Color color,
  Color frameColor,
) {
  const gap = 10.0;
  const cellHeight = 82.0;
  final bounds = pattern.getBounds();
  final cellWidth = (practiceSize.width - 2 * practiceMargin - 2 * gap) / 3;
  final frame = Paint()
    ..color = frameColor.withValues(alpha: color.a * 0.49)
    ..strokeWidth = 0.9
    ..style = PaintingStyle.stroke;
  for (var row = 0; row < 5; row++) {
    for (var column = 0; column < 3; column++) {
      final rect = Rect.fromLTWH(
        practiceMargin + column * (cellWidth + gap),
        practiceMargin + row * (cellHeight + gap),
        cellWidth,
        cellHeight,
      );
      canvas.drawRect(rect, frame);
      if (column == 2) continue;
      final scale = math.min(
        (cellWidth - 18) / bounds.width,
        (cellHeight - 22) / bounds.height,
      );
      canvas.save();
      canvas.translate(
        rect.center.dx - bounds.center.dx * scale,
        rect.center.dy - bounds.center.dy * scale,
      );
      canvas.scale(scale);
      canvas.drawPath(
        pattern,
        Paint()
          ..color = column == 0
              ? color
              : color.withValues(alpha: color.a * 0.36)
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.65 / scale,
      );
      canvas.restore();
    }
  }
}

PracticeFill practiceColumnMode(int column, {bool includeTrace = true}) =>
    switch (column) {
      0 => PracticeFill.model,
      1 when includeTrace => PracticeFill.trace,
      _ => PracticeFill.dotted,
    };

void _paintRepeatedStudy(
  Canvas canvas,
  NotePage page,
  Color color,
  Color frameColor, {
  Path? pattern,
  List<Offset>? points,
}) {
  final rows = page.practiceRows!;
  final columns = page.practiceColumns;
  final boxes = page.practiceLayout == PracticeLayout.boxes;
  final frame = Paint()
    ..color = frameColor.withValues(alpha: color.a * 0.55)
    ..strokeWidth = 0.75
    ..style = PaintingStyle.stroke;
  final available = (Offset.zero & practiceSize).deflate(practiceMargin);
  const gap = 7.0;
  final cellWidth =
      (available.width - (boxes ? (columns - 1) * gap : 0)) / columns;
  final cellHeight = (available.height - (boxes ? (rows - 1) * gap : 0)) / rows;
  final fontSize = page.guideSize!;
  final sample = pattern == null ? _line(page.text, fontSize, color) : null;
  final baseline = sample?.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  final patternBounds = pattern?.getBounds();

  for (var row = 0; row < rows; row++) {
    final top = available.top + row * (cellHeight + (boxes ? gap : 0));
    final writingLine = top + cellHeight * 0.69;
    if (!boxes) {
      canvas.drawLine(
        Offset(available.left, writingLine),
        Offset(available.right, writingLine),
        frame,
      );
      final guide = frame.color;
      frame.color = guide.withValues(alpha: guide.a * 0.5);
      final midline = writingLine - cellHeight * 0.24;
      for (var x = available.left; x + 3 < available.right; x += 6) {
        canvas.drawLine(Offset(x, midline), Offset(x + 3, midline), frame);
      }
      frame.color = guide;
    }
    for (var column = 0; column < columns; column++) {
      final rect = Rect.fromLTWH(
        available.left + column * (cellWidth + (boxes ? gap : 0)),
        top,
        cellWidth,
        cellHeight,
      );
      if (boxes) canvas.drawRect(rect, frame);
      final mode = practiceColumnMode(
        column,
        includeTrace: page.includeTraceColumn,
      );
      final strength = mode == PracticeFill.trace ? 0.38 : 1.0;
      final modelColor = color.withValues(alpha: color.a * strength);
      final inset = math.min(6.0, cellWidth * 0.1);
      final inner = rect.deflate(inset);
      canvas.save();
      if (pattern != null && patternBounds != null) {
        final scale = math.min(
          inner.width / patternBounds.width,
          inner.height / patternBounds.height * 0.77,
        );
        final centerY = boxes
            ? rect.center.dy
            : writingLine - patternBounds.height * scale / 2;
        canvas.translate(
          rect.center.dx - patternBounds.center.dx * scale,
          centerY - patternBounds.center.dy * scale,
        );
        canvas.scale(scale);
        if (mode == PracticeFill.dotted) {
          final paint = Paint()..color = modelColor;
          for (final metric in pattern.computeMetrics()) {
            for (
              var distance = 0.0;
              distance <= metric.length;
              distance += 5.2 / scale
            ) {
              final point = metric.getTangentForOffset(distance);
              if (point != null)
                canvas.drawCircle(point.position, 0.88 / scale, paint);
            }
          }
        } else {
          canvas.drawPath(
            pattern,
            Paint()
              ..color = modelColor
              ..style = PaintingStyle.stroke
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = 1.5 / scale,
          );
        }
      } else if (sample != null && baseline != null) {
        final scale = math.min(
          inner.width / math.max(1, sample.width),
          inner.height / sample.height,
        );
        final originY = boxes
            ? rect.center.dy - sample.height * scale / 2
            : writingLine - baseline * scale;
        canvas.translate(rect.center.dx - sample.width * scale / 2, originY);
        canvas.scale(scale);
        if (mode == PracticeFill.dotted && points != null) {
          final paint = Paint()..color = modelColor;
          for (final point in points) {
            canvas.drawCircle(point, fontSize * 0.027, paint);
          }
        } else if (strength == 1) {
          sample.paint(canvas, Offset.zero);
        } else {
          final faint = _line(page.text, fontSize, modelColor);
          faint.paint(canvas, Offset.zero);
          faint.dispose();
        }
      }
      canvas.restore();
    }
  }
  sample?.dispose();
}

Future<List<List<Offset>>> practicePoints(NotePage page) async {
  final points = <List<Offset>>[];
  for (final row in page.text.split('\n')) {
    points.add(
      row.trim().isEmpty ? const [] : await _centerline(row, page.guideSize!),
    );
  }
  return points;
}

Future<List<Offset>> _centerline(String text, double size) async {
  const scale = 3;
  const pad = 4;
  final painter = _line(text, size, Colors.black);
  final width = ((painter.width + 2 * pad) * scale).ceil();
  final height = ((painter.height + 2 * pad) * scale).ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale.toDouble());
  painter.paint(canvas, Offset(pad.toDouble(), pad.toDouble()));
  painter.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  picture.dispose();
  final pixels = await image.toByteData();
  image.dispose();
  if (pixels == null) return const [];
  final mask = Uint8List(width * height);
  for (var i = 0; i < mask.length; i++) {
    mask[i] = pixels.getUint8(i * 4 + 3) >= 120 ? 1 : 0;
  }
  _thin(mask, width, height);
  final points = <Offset>[];
  final spacing = math.max(6, (size * 0.31).round());
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      if (mask[y * width + x] == 0) continue;
      points.add(Offset((x + 0.5) / scale - pad, (y + 0.5) / scale - pad));
      for (var dy = 0; dy <= spacing && y + dy < height; dy++) {
        final reach = math.sqrt(spacing * spacing - dy * dy).floor();
        final row = (y + dy) * width;
        mask.fillRange(
          row + math.max(0, x - reach),
          row + math.min(width, x + reach + 1),
          0,
        );
      }
    }
  }
  return points;
}

// Zhang–Suen thinning preserves connections between cursive letters.
void _thin(Uint8List mask, int width, int height) {
  final offsets = [
    -width,
    1 - width,
    1,
    1 + width,
    width,
    width - 1,
    -1,
    -1 - width,
  ];
  final neighbors = Uint8List(8);
  bool changed;
  do {
    changed = false;
    for (var pass = 0; pass < 2; pass++) {
      final removals = <int>[];
      for (var y = 1; y < height - 1; y++) {
        for (var x = 1; x < width - 1; x++) {
          final i = y * width + x;
          if (mask[i] == 0) continue;
          var count = 0;
          var transitions = 0;
          for (var n = 0; n < 8; n++) {
            neighbors[n] = mask[i + offsets[n]];
            count += neighbors[n];
            if (neighbors[n] == 0 && mask[i + offsets[(n + 1) % 8]] == 1) {
              transitions++;
            }
          }
          if (count < 2 || count > 6 || transitions != 1) continue;
          final n = neighbors[0],
              e = neighbors[2],
              s = neighbors[4],
              w = neighbors[6];
          final blocked = pass == 0
              ? n * e * s + e * s * w
              : n * e * w + n * s * w;
          if (blocked == 0) removals.add(i);
        }
      }
      for (final i in removals) {
        mask[i] = 0;
      }
      changed = changed || removals.isNotEmpty;
    }
  } while (changed);
}

class PracticePatternPreview extends CustomPainter {
  const PracticePatternPreview(this.path, this.color);

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = path.getBounds();
    final scale = math.min(
      (size.width - 4) / bounds.width,
      (size.height - 4) / bounds.height,
    );
    canvas.save();
    canvas.translate(
      size.width / 2 - bounds.center.dx * scale,
      size.height / 2 - bounds.center.dy * scale,
    );
    canvas.scale(scale);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 1.65 / scale
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PracticePatternPreview oldDelegate) =>
      oldDelegate.path != path || oldDelegate.color != color;
}

final practicePatterns = <String, Path>{
  'Ondas': Path()
    ..moveTo(0, 47)
    ..quadraticBezierTo(15, 5, 30, 47)
    ..quadraticBezierTo(45, 89, 60, 47)
    ..quadraticBezierTo(75, 5, 90, 47)
    ..quadraticBezierTo(105, 89, 120, 47)
    ..quadraticBezierTo(135, 5, 150, 47),
  'Bucles': Path()
    ..moveTo(0, 55)
    ..cubicTo(20, 55, 37, 8, 23, 9)
    ..cubicTo(10, 10, 13, 55, 38, 55)
    ..cubicTo(58, 55, 75, 8, 61, 9)
    ..cubicTo(48, 10, 51, 55, 76, 55)
    ..cubicTo(96, 55, 113, 8, 99, 9)
    ..cubicTo(86, 10, 89, 55, 114, 55)
    ..cubicTo(134, 55, 151, 8, 137, 9)
    ..cubicTo(124, 10, 127, 55, 152, 55),
  'Arcos': Path()
    ..moveTo(0, 55)
    ..quadraticBezierTo(15, -15, 30, 55)
    ..quadraticBezierTo(45, -15, 60, 55)
    ..quadraticBezierTo(75, -15, 90, 55)
    ..quadraticBezierTo(105, -15, 120, 55)
    ..quadraticBezierTo(135, -15, 150, 55),
  'Espirales': Path()
    ..moveTo(27, 34)
    ..cubicTo(30, 20, 52, 25, 46, 42)
    ..cubicTo(40, 60, 10, 52, 10, 34)
    ..cubicTo(10, 7, 51, 1, 66, 26)
    ..cubicTo(82, 53, 106, 57, 120, 42)
    ..cubicTo(135, 27, 112, 14, 105, 25)
    ..cubicTo(99, 33, 108, 39, 114, 33),
  'Zigzag': Path()
    ..moveTo(0, 55)
    ..lineTo(15, 15)
    ..lineTo(30, 55)
    ..lineTo(45, 15)
    ..lineTo(60, 55)
    ..lineTo(75, 15)
    ..lineTo(90, 55)
    ..lineTo(105, 15)
    ..lineTo(120, 55)
    ..lineTo(135, 15)
    ..lineTo(150, 55),
  'Círculos': Path()
    ..addOval(const Rect.fromLTWH(0, 8, 44, 44))
    ..addOval(const Rect.fromLTWH(53, 8, 44, 44))
    ..addOval(const Rect.fromLTWH(106, 8, 44, 44)),
  'Cuadrados': Path()
    ..addRect(const Rect.fromLTWH(0, 8, 44, 44))
    ..addRect(const Rect.fromLTWH(53, 8, 44, 44))
    ..addRect(const Rect.fromLTWH(106, 8, 44, 44)),
  'Triángulos': Path()
    ..moveTo(22, 8)
    ..lineTo(44, 52)
    ..lineTo(0, 52)
    ..close()
    ..moveTo(75, 8)
    ..lineTo(97, 52)
    ..lineTo(53, 52)
    ..close()
    ..moveTo(128, 8)
    ..lineTo(150, 52)
    ..lineTo(106, 52)
    ..close(),
  'Óvalos': Path()
    ..moveTo(25, 13)
    ..cubicTo(7, 9, 0, 54, 17, 56)
    ..cubicTo(34, 58, 45, 15, 25, 13)
    ..close()
    ..moveTo(76, 13)
    ..cubicTo(58, 9, 51, 54, 68, 56)
    ..cubicTo(85, 58, 96, 15, 76, 13)
    ..close()
    ..moveTo(127, 13)
    ..cubicTo(109, 9, 102, 54, 119, 56)
    ..cubicTo(136, 58, 147, 15, 127, 13)
    ..close(),
};
