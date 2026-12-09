import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models.dart';
import '../theme.dart';
import '../widgets/ink_canvas.dart';
import '../widgets/practice_sheet.dart';
import 'export_file.dart';

enum SheetBackground { light, dark, none }

class SheetExportOptions {
  const SheetExportOptions({
    required this.background,
    required this.includeGuide,
    required this.includeInk,
    required this.darkTheme,
  });

  final SheetBackground background;
  final bool includeGuide;
  final bool includeInk;
  final bool darkTheme;

  bool get hasPaper => background != SheetBackground.none;
  bool get dark => hasPaper ? background == SheetBackground.dark : darkTheme;

  Color inkColor(Color color) {
    if (!hasPaper || dark == darkTheme) return color;
    final argb = color.toARGB32();
    final rgb = argb & 0x00FFFFFF;
    final int swapped;
    if (rgb == 0xFFFFFF) {
      swapped = PaperColors.defaultInk.toARGB32() & 0x00FFFFFF;
    } else if (rgb == 0 ||
        rgb == (PaperColors.defaultInk.toARGB32() & 0x00FFFFFF)) {
      swapped = 0xFFFFFF;
    } else {
      return color;
    }
    return Color((argb & 0xFF000000) | swapped);
  }
}

Future<Uint8List> renderSheetPng(
  NotePage page,
  SheetExportOptions options, {
  bool fullPage = false,
}) async {
  final ink = options.includeInk ? inkBounds(page.strokes) : null;
  final frameSheet =
      page.isPractice && (fullPage || options.includeGuide || options.hasPaper);
  final area = frameSheet
      ? Offset.zero & practiceSize
      : (ink?.inflate(40) ?? (Offset.zero & practiceSize));
  final scale = math.min(2.0, 8192 / area.longestSide);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  canvas.clipRect(Offset.zero & area.size);

  if (frameSheet) {
    final points = options.includeGuide && page.needsDottedText
        ? await practicePoints(page)
        : null;
    paintPracticeSheet(
      canvas,
      page,
      points: points,
      includeGuide: options.includeGuide,
      includeBackground: options.hasPaper,
      dark: options.dark,
    );
  } else {
    if (options.hasPaper) {
      canvas.drawRect(
        Offset.zero & area.size,
        Paint()..color = PaperColors.sheet(options.dark),
      );
    }
    if (options.includeGuide && !page.isPractice) {
      paintPaperGuides(
        canvas,
        area.size,
        page.paper,
        dark: options.dark,
        origin: -area.topLeft,
      );
    }
  }

  if (options.includeInk) {
    canvas.translate(-area.left, -area.top);
    paintInkStrokes(canvas, page.strokes, colorForExport: options.inkColor);
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    (area.width * scale).ceil(),
    (area.height * scale).ceil(),
  );
  picture.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (data == null) throw StateError('No se pudo renderizar la hoja');
  return data.buffer.asUint8List();
}

Future<String> savePracticePdf(Note note, SheetExportOptions options) async {
  final document = pw.Document(title: note.title);
  final pages = note.pages
      .map((page) => NotePage.fromJson(page.toJson()))
      .toList();
  for (final page in pages) {
    final image = pw.MemoryImage(
      await renderSheetPng(page, options, fullPage: true),
    );
    document.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(
          image,
          fit: pw.BoxFit.contain,
          width: PdfPageFormat.a4.width,
          height: PdfPageFormat.a4.height,
        ),
      ),
    );
  }
  final suffix = options.includeGuide
      ? (options.includeInk ? 'hoja' : 'guia')
      : 'tinta';
  return saveExport(await document.save(), 'zengraph-${note.id}-$suffix.pdf');
}
