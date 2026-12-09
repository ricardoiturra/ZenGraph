import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import '../models.dart';
import 'practice_sheet.dart';
import '../theme.dart';

enum InkTool { pen, eraser, text, hand }

bool _isTouch(PointerEvent e) => e.kind == PointerDeviceKind.touch;

/// Vector ink surface used by an infinite canvas.
///
/// Strokes live in world coordinates; [origin] is where world (0,0) sits inside
/// this widget. The widget itself is a large square the parent scales and
/// translates, so nothing is ever clipped to a page.
class InkCanvas extends StatefulWidget {
  const InkCanvas({
    super.key,
    required this.page,
    required this.tool,
    required this.color,
    required this.width,
    required this.origin,
    this.stylusOnly = true,
    this.enabled = true,
    this.onTouchRejected,
    this.onMultiTouch,
    this.onStrokeActive,
    this.onCommit,
  });

  final NotePage page;
  final InkTool tool;
  final Color color;
  final double width;

  /// Position of world (0,0) inside this widget, in local pixels.
  final Offset origin;
  final bool stylusOnly;
  final bool enabled;

  /// Called when a finger touches the canvas while [stylusOnly] is on.
  final VoidCallback? onTouchRejected;

  /// Called when the pointer count crosses between one and many.
  final ValueChanged<bool>? onMultiTouch;

  /// Called with true when a stroke starts and false when it ends, so the
  /// editor can hide its chrome while the user is drawing.
  final ValueChanged<bool>? onStrokeActive;
  final VoidCallback? onCommit;

  @override
  State<InkCanvas> createState() => _InkCanvasState();
}

class _InkCanvasState extends State<InkCanvas> {
  final List<StrokePoint> _live = <StrokePoint>[];
  final Set<int> _pointers = <int>{};
  Offset? _cursor;

  /// Set while two or more pointers are down: the gesture belongs to zoom/pan.
  bool _cancelled = false;
  bool _pressureSensitive = false;

  void _notifyPointers() {
    widget.onMultiTouch?.call(_pointers.length > 1);
  }

  Offset _world(Offset local) => local - widget.origin;

  void _down(PointerDownEvent e) {
    if (!widget.enabled) return;
    if (widget.stylusOnly && _isTouch(e)) {
      widget.onTouchRejected?.call();
      return;
    }
    _pointers.add(e.pointer);
    if (_pointers.length > 1) {
      _cancelled = true;
      _notifyPointers();
      if (_live.isNotEmpty) {
        setState(_live.clear);
        widget.onStrokeActive?.call(false);
      }
      return;
    }
    if (widget.page.isPractice &&
        !(Offset.zero & practiceSize).contains(_world(e.localPosition))) {
      return;
    }
    setState(() => _cursor = e.localPosition);
    if (widget.tool == InkTool.eraser) {
      _eraseAt(_world(e.localPosition));
      return;
    }
    if (widget.tool != InkTool.pen) return;
    _pressureSensitive =
        e.kind == PointerDeviceKind.stylus ||
        e.kind == PointerDeviceKind.invertedStylus;
    _live
      ..clear()
      ..add(_point(e));
    widget.onStrokeActive?.call(true);
    setState(() {});
  }

  void _move(PointerMoveEvent e) {
    if (!widget.enabled || !_pointers.contains(e.pointer) || _cancelled) return;
    if (widget.page.isPractice &&
        !(Offset.zero & practiceSize).contains(_world(e.localPosition))) {
      return;
    }
    setState(() => _cursor = e.localPosition);
    if (widget.tool == InkTool.eraser) {
      _eraseAt(_world(e.localPosition));
      return;
    }
    if (widget.tool != InkTool.pen || _live.isEmpty) return;
    final p = _point(e);
    final last = _live.last;
    if ((p.x - last.x).abs() + (p.y - last.y).abs() < 0.6 &&
        (p.p - last.p).abs() < 0.04)
      return;
    setState(() => _live.add(p));
  }

  void _up(PointerUpEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.isEmpty) {
      _notifyPointers();
      if (_cancelled) {
        _cancelled = false;
        setState(_live.clear);
        return;
      }
    }
    if (!widget.enabled) return;
    if (widget.stylusOnly && _isTouch(e)) return;
    if (widget.tool != InkTool.pen) return;
    if (_live.isNotEmpty && !_cancelled) {
      widget.page.strokes.add(
        Stroke(
          points: List<StrokePoint>.of(_live),
          color: widget.color.toARGB32(),
          width: widget.width,
          pressureSensitive: _pressureSensitive,
        ),
      );
      widget.onCommit?.call();
    }
    widget.onStrokeActive?.call(false);
    setState(_live.clear);
  }

  void _cancel(PointerCancelEvent e) {
    _pointers.remove(e.pointer);
    if (_pointers.isEmpty) {
      _cancelled = false;
      _notifyPointers();
    }
    setState(_live.clear);
    widget.onStrokeActive?.call(false);
  }

  StrokePoint _point(PointerEvent event) {
    final world = _world(event.localPosition);
    final range = event.pressureMax - event.pressureMin;
    final pressure = _pressureSensitive && range > 0 && event.pressure.isFinite
        ? ((event.pressure - event.pressureMin) / range).clamp(0.0, 1.0)
        : 1.0;
    return StrokePoint(world.dx, world.dy, pressure);
  }

  void _eraseAt(Offset world) {
    var removed = false;
    widget.page.strokes.removeWhere((s) {
      final hit = _hitTest(s, world, widget.width * 2.2);
      if (hit) removed = true;
      return hit;
    });
    if (removed) {
      widget.onCommit?.call();
      setState(() {});
    }
  }

  bool _hitTest(Stroke s, Offset o, double radius) {
    for (var i = 1; i < s.points.length; i++) {
      final a = Offset(s.points[i - 1].x, s.points[i - 1].y);
      final b = Offset(s.points[i].x, s.points[i].y);
      if (_distanceToSegment(o, a, b) <= radius + s.width / 2) return true;
    }
    if (s.points.length == 1) {
      final a = Offset(s.points.first.x, s.points.first.y);
      if ((o - a).distance <= radius) return true;
    }
    return false;
  }

  static double _distanceToSegment(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
    if (len2 == 0) return (p - a).distance;
    var t = ((p.dx - a.dx) * ab.dx + (p.dy - a.dy) * ab.dy) / len2;
    t = t.clamp(0.0, 1.0);
    return (p - Offset(a.dx + ab.dx * t, a.dy + ab.dy * t)).distance;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final interactive =
        widget.enabled &&
        widget.tool != InkTool.hand &&
        widget.tool != InkTool.text;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _cancel,
      child: MouseRegion(
        cursor: interactive ? SystemMouseCursors.precise : MouseCursor.defer,
        child: CustomPaint(
          painter: _InkPainter(
            strokes: widget.page.strokes,
            live: _live,
            liveColor: widget.color,
            liveWidth: widget.width,
            livePressureSensitive: _pressureSensitive,
            origin: widget.origin,
            cursor: interactive ? _cursor : null,
            eraser: widget.tool == InkTool.eraser,
            eraserRadius: widget.width * 2.2,
            dark: dark,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// Paints strokes that already use world coordinates. Callers translate the
/// canvas so world (0,0) lands where they want it.
void paintInkStrokes(
  Canvas canvas,
  List<Stroke> strokes, {
  Color Function(Color)? colorForExport,
}) {
  for (final s in strokes) {
    _paintStroke(
      canvas,
      s.points,
      colorForExport?.call(Color(s.color)) ?? Color(s.color),
      s.width,
      pressureSensitive: s.pressureSensitive,
    );
  }
}

void _paintStroke(
  Canvas canvas,
  List<StrokePoint> pts,
  Color color,
  double width, {
  required bool pressureSensitive,
}) {
  if (pts.isEmpty) return;
  if (pressureSensitive) {
    _paintPressureStroke(canvas, pts, color, width);
    return;
  }
  if (pts.length == 1) {
    canvas.drawCircle(
      Offset(pts.first.x, pts.first.y),
      width / 2,
      Paint()..color = color,
    );
    return;
  }
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  final path = Path()..moveTo(pts.first.x, pts.first.y);
  for (var i = 1; i < pts.length - 1; i++) {
    final c = Offset(pts[i].x, pts[i].y);
    final n = Offset(pts[i + 1].x, pts[i + 1].y);
    final mid = Offset((c.dx + n.dx) / 2, (c.dy + n.dy) / 2);
    path.quadraticBezierTo(c.dx, c.dy, mid.dx, mid.dy);
  }
  final last = pts.last;
  path.lineTo(last.x, last.y);
  canvas.drawPath(path, paint);
}

void _paintPressureStroke(
  Canvas canvas,
  List<StrokePoint> points,
  Color color,
  double width,
) {
  final outline = Path();
  var center = Offset(points.first.x, points.first.y);
  var radius = width * (0.30 + 0.70 * points.first.p) / 2;
  outline.addOval(Rect.fromCircle(center: center, radius: radius));

  void append(Offset next, double nextRadius) {
    final delta = next - center;
    final distance = delta.distance;
    if (distance > 0) {
      final normal = Offset(-delta.dy, delta.dx) / distance;
      outline.addPolygon([
        center - normal * radius,
        next - normal * nextRadius,
        next + normal * nextRadius,
        center + normal * radius,
      ], true);
    }
    outline.addOval(Rect.fromCircle(center: next, radius: nextRadius));
    center = next;
    radius = nextRadius;
  }

  for (var index = 1; index < points.length - 1; index++) {
    final control = points[index];
    final following = points[index + 1];
    final controlPosition = Offset(control.x, control.y);
    final end = Offset(
      (control.x + following.x) / 2,
      (control.y + following.y) / 2,
    );
    final start = center;
    final startRadius = radius;
    final controlRadius = width * (0.30 + 0.70 * control.p) / 2;
    final endRadius = width * (0.30 + 0.35 * (control.p + following.p)) / 2;
    final steps = math.max(1, ((end - start).distance / 3).ceil()).clamp(1, 12);
    for (var step = 1; step <= steps; step++) {
      final t = step / steps;
      final curve = Offset.lerp(
        Offset.lerp(start, controlPosition, t),
        Offset.lerp(controlPosition, end, t),
        t,
      )!;
      final smoothedRadius = lerpDouble(
        lerpDouble(startRadius, controlRadius, t),
        lerpDouble(controlRadius, endRadius, t),
        t,
      )!;
      append(curve, smoothedRadius);
    }
  }
  final last = points.last;
  if (points.length > 1) {
    append(Offset(last.x, last.y), width * (0.30 + 0.70 * last.p) / 2);
  }
  canvas.drawPath(outline, Paint()..color = color);
}

/// Bounding box of every stroke on the page, in world coordinates.
Rect? inkBounds(List<Stroke> strokes) {
  var minX = double.infinity, minY = double.infinity;
  var maxX = -double.infinity, maxY = -double.infinity;
  for (final s in strokes) {
    for (final p in s.points) {
      if (p.x < minX) minX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.x > maxX) maxX = p.x;
      if (p.y > maxY) maxY = p.y;
    }
  }
  if (minX == double.infinity) return null;
  return Rect.fromLTRB(minX, minY, maxX, maxY);
}

class _InkPainter extends CustomPainter {
  _InkPainter({
    required this.strokes,
    required this.live,
    required this.liveColor,
    required this.liveWidth,
    required this.livePressureSensitive,
    required this.origin,
    required this.cursor,
    required this.eraser,
    required this.eraserRadius,
    required this.dark,
  }) : liveCount = live.length,
       strokeCount = strokes.length;

  final List<Stroke> strokes;
  final List<StrokePoint> live;
  final Color liveColor;
  final double liveWidth;
  final bool livePressureSensitive;
  final int liveCount;
  final int strokeCount;
  final Offset origin;
  final Offset? cursor;
  final bool eraser;
  final double eraserRadius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    paintInkStrokes(canvas, strokes);
    if (live.isNotEmpty) {
      _paintStroke(
        canvas,
        live,
        liveColor,
        liveWidth,
        pressureSensitive: livePressureSensitive,
      );
    }
    canvas.restore();

    if (eraser && cursor != null) {
      canvas.drawCircle(
        cursor!,
        eraserRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = (dark ? Colors.white : Colors.black).withValues(
            alpha: 0.35,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InkPainter old) =>
      old.strokes != strokes ||
      old.liveCount != liveCount ||
      old.strokeCount != strokeCount ||
      old.dark != dark ||
      old.cursor != cursor ||
      old.origin != origin;
}

/// Viewport-sized paper backdrop for the infinite canvas.
///
/// [scale] and [offset] come from the page transform, so the guides move with
/// the ink instead of being drawn across the whole world.
class PaperBackground extends StatelessWidget {
  const PaperBackground({
    super.key,
    required this.style,
    required this.scale,
    required this.offset,
    required this.dark,
  });

  final PaperStyle style;
  final double scale;
  final Offset offset;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PaperPainter(
        style: style,
        dark: dark,
        scale: scale,
        offset: offset,
      ),
      size: Size.infinite,
    );
  }
}

void paintPaperGuides(
  Canvas canvas,
  Size size,
  PaperStyle style, {
  required bool dark,
  required Offset origin,
}) {
  _PaperPainter(
    style: style,
    dark: dark,
    scale: 1.0,
    offset: origin,
  ).paint(canvas, size);
}

class _PaperPainter extends CustomPainter {
  _PaperPainter({
    required this.style,
    required this.dark,
    required this.scale,
    required this.offset,
  });

  final PaperStyle style;
  final bool dark;
  final double scale;
  final Offset offset;

  static const double _worldGap = 28;

  @override
  void paint(Canvas canvas, Size size) {
    final spacing = _worldGap * scale;
    if (spacing < 4) return; // too dense to be readable when zoomed out
    final phaseX = offset.dx % spacing;
    final phaseY = offset.dy % spacing;
    final paint = Paint()
      ..color = PaperColors.guide(dark)
      ..strokeWidth = 1;

    switch (style) {
      case PaperStyle.blank:
        return;
      case PaperStyle.ruled:
        for (var y = phaseY; y < size.height; y += spacing) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
      case PaperStyle.grid:
        for (var y = phaseY; y < size.height; y += spacing) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
        }
        for (var x = phaseX; x < size.width; x += spacing) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
        }
      case PaperStyle.dotted:
        final dot = Paint()..color = PaperColors.guide(dark);
        for (var y = phaseY; y < size.height; y += spacing) {
          for (var x = phaseX; x < size.width; x += spacing) {
            canvas.drawCircle(Offset(x, y), 1.1, dot);
          }
        }
    }
  }

  @override
  bool shouldRepaint(covariant _PaperPainter old) =>
      old.style != style ||
      old.dark != dark ||
      old.scale != scale ||
      old.offset != offset;
}

/// Scaled-down rendering of a page's ink, used by note cards.
class InkThumbnail extends StatelessWidget {
  const InkThumbnail({super.key, required this.page, this.padding = 6});

  final NotePage page;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (page.isPractice) {
      return FittedBox(
        fit: BoxFit.contain,
        child: CustomPaint(
          size: practiceSize,
          painter: _PracticeThumb(page, dark),
        ),
      );
    }
    if (page.strokes.isEmpty) {
      final text = page.text.trim();
      if (text.isEmpty) {
        return Container(
          color: PaperColors.guide(dark).withValues(alpha: 0.35),
          alignment: Alignment.center,
          child: Icon(
            Icons.notes_rounded,
            size: 18,
            color: PaperColors.ink(dark).withValues(alpha: 0.35),
          ),
        );
      }
      return Container(
        color: PaperColors.sheet(dark),
        padding: const EdgeInsets.fromLTRB(9, 10, 9, 8),
        alignment: Alignment.topLeft,
        child: Text(
          text,
          maxLines: 9,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: 6.4,
            height: 1.55,
            color: PaperColors.ink(dark).withValues(alpha: 0.85),
          ),
        ),
      );
    }
    return CustomPaint(
      painter: _ThumbPainter(page.strokes, padding, dark),
      size: Size.infinite,
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.strokes, this.padding, this.dark);

  final List<Stroke> strokes;
  final double padding;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = PaperColors.sheet(dark),
    );
    final bounds = inkBounds(strokes);
    if (bounds == null) return;
    final w = bounds.width.clamp(1.0, double.infinity);
    final h = bounds.height.clamp(1.0, double.infinity);
    final scale = ((size.width - padding * 2) / w).clamp(0.01, 4.0);
    final scaleY = ((size.height - padding * 2) / h).clamp(0.01, 4.0);
    final s = scale < scaleY ? scale : scaleY;
    final dx = (size.width - w * s) / 2;
    final dy = (size.height - h * s) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(s);
    canvas.translate(-bounds.left, -bounds.top);
    paintInkStrokes(canvas, strokes);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ThumbPainter old) =>
      old.strokes != strokes || old.dark != dark;
}

class _PracticeThumb extends CustomPainter {
  _PracticeThumb(this.page, this.dark);
  final NotePage page;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    paintPracticeSheet(canvas, page, dark: dark);
    paintInkStrokes(canvas, page.strokes);
  }

  @override
  bool shouldRepaint(_PracticeThumb oldDelegate) => true;
}
