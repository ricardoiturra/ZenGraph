import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zengraph/main.dart';
import 'package:zengraph/models.dart';
import 'package:zengraph/store.dart';
import 'package:zengraph/util/sheet_export.dart';
import 'package:zengraph/widgets/practice_sheet.dart';
import 'package:zengraph/widgets/ink_canvas.dart';

void main() {
  testWidgets('ZenGraph opens in practice and retains free notes', (
    tester,
  ) async {
    final store = AppStore();
    await tester.pumpWidget(ZenGraphApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Empezar a escribir'), findsOneWidget);
    expect(find.text('Elegir sonido'), findsOneWidget);
    await tester.tap(find.text('Cuadernos'));
    await tester.pumpAndSettle();
    expect(find.text('Nueva'), findsOneWidget);
  });

  testWidgets(
    'text pagination preserves all words and continues on the saved page',
    (tester) async {
      final words = List.generate(450, (i) => 'palabra$i');
      final pages = paginatePractice(
        words.join(' '),
        29,
        dotted: false,
        paper: PaperStyle.grid,
      );
      expect(pages.length, greaterThan(1));
      expect(
        pages.map((page) => page.text).join('\n').split(RegExp(r'\s+')),
        words,
      );

      final store = AppStore();
      final note = store.createNote(title: 'Práctica', pages: pages);
      note.practicePage = 1;
      final restored = Note.fromJson(note.toJson());
      expect(restored.practicePage, 1);
      expect(restored.pages[1].text, pages[1].text);
      expect(restored.pages[1].isPractice, isTrue);

      await tester.pumpWidget(ZenGraphApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();
      expect(find.text('2/${pages.length}'), findsOneWidget);
    },
  );

  test(
    'full-sheet layout is preserved and personal text is never repeated',
    () {
      final page = NotePage(
        guidePattern: 'Ondas',
        guideSize: 29,
        copySheet: true,
        practiceRows: 12,
        practiceColumns: 5,
        practiceLayout: PracticeLayout.lines,
        practiceFill: PracticeFill.complete,
      );
      final restored = NotePage.fromJson(page.toJson());
      expect(restored.practiceRows, 12);
      expect(restored.practiceColumns, 5);
      expect(restored.practiceLayout, PracticeLayout.lines);
      expect(restored.practiceFill, PracticeFill.complete);

      final pages = paginatePractice(
        'Mi único renglón\n\n',
        29,
        dotted: false,
        paper: PaperStyle.blank,
      );
      expect(pages.single.text, 'Mi único renglón');
      expect(pages.single.practiceRows, isNull);
    },
  );

  test('strokes can omit the light guide without omitting dotted practice', () {
    final page = NotePage(
      guidePattern: 'Ondas',
      guideSize: 29,
      practiceRows: 8,
      practiceColumns: 2,
      includeTraceColumn: false,
    );
    final restored = NotePage.fromJson(page.toJson());
    expect(restored.includeTraceColumn, isFalse);
    expect(
      practiceColumnMode(0, includeTrace: restored.includeTraceColumn),
      PracticeFill.model,
    );
    expect(
      practiceColumnMode(1, includeTrace: restored.includeTraceColumn),
      PracticeFill.dotted,
    );
  });

  test('generated sheets use a fixed practice order by column', () {
    expect(practiceColumnMode(0), PracticeFill.model);
    expect(practiceColumnMode(1), PracticeFill.trace);
    expect(
      List.generate(6, (index) => practiceColumnMode(index + 2)),
      everyElement(PracticeFill.dotted),
    );
    final letters = NotePage(text: 'ñ', guideSize: 39, practiceRows: 8);
    expect(letters.needsDottedText, isTrue);
    expect(
      NotePage(
        text: 'ñ',
        guideSize: 39,
        practiceRows: 8,
        practiceColumns: 2,
      ).needsDottedText,
      isFalse,
    );
  });

  test('custom text keeps selected bands in their fixed order', () {
    final pages = paginatePractice(
      'Una línea',
      29,
      dotted: false,
      paper: PaperStyle.blank,
      textBands: {
        PracticeTextBand.blank,
        PracticeTextBand.dotted,
        PracticeTextBand.model,
      },
    );
    final page = NotePage.fromJson(pages.single.toJson());
    expect(page.textBands, [
      PracticeTextBand.model,
      PracticeTextBand.dotted,
      PracticeTextBand.blank,
    ]);
    expect(page.needsDottedText, isTrue);
    expect(
      () => paginatePractice(
        'Una línea',
        29,
        dotted: false,
        paper: PaperStyle.blank,
        textBands: {PracticeTextBand.blank},
      ),
      throwsArgumentError,
    );
  });

  testWidgets('Zen resumes one word at a time and navigates both ways', (
    tester,
  ) async {
    final words = zenPractice(
      'Respira \n con calma.',
      29,
      PracticeTextBand.trace,
    );
    expect(words.map((page) => page.text), ['Respira', 'con', 'calma.']);
    expect(words.every((page) => page.zenWord), isTrue);
    final store = AppStore();
    final note = store.createNote(title: 'Modo Zen', pages: words);
    note.practicePage = 1;
    await tester.pumpWidget(ZenGraphApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
    await tester.tap(find.byTooltip('Palabra siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('3/3'), findsOneWidget);
    await tester.tap(find.byTooltip('Tamaño de palabra'));
    await tester.pumpAndSettle();
    final slider = tester.getRect(find.byType(Slider));
    await tester.tapAt(Offset(slider.right - 28, slider.center.dy));
    await tester.pumpAndSettle();
    expect(note.zenZoom, greaterThan(1));
    expect(Note.fromJson(note.toJson()).zenZoom, note.zenZoom);
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Palabra anterior'));
    await tester.pumpAndSettle();
    expect(find.text('2/3'), findsOneWidget);
  });

  testWidgets('stylus pressure is saved and heavy ink renders wider', (
    tester,
  ) async {
    final page = NotePage();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 220,
            height: 120,
            child: InkCanvas(
              page: page,
              tool: InkTool.pen,
              color: Colors.black,
              width: 20,
              origin: Offset.zero,
            ),
          ),
        ),
      ),
    );
    final top = tester.getTopLeft(find.byType(InkCanvas));
    await tester.sendEventToBinding(
      PointerDownEvent(
        pointer: 23,
        kind: PointerDeviceKind.stylus,
        position: top + const Offset(20, 50),
        pressure: 0.2,
        pressureMin: 0,
        pressureMax: 2,
      ),
    );
    await tester.sendEventToBinding(
      PointerMoveEvent(
        pointer: 23,
        kind: PointerDeviceKind.stylus,
        position: top + const Offset(180, 50),
        pressure: 2,
        pressureMin: 0,
        pressureMax: 2,
      ),
    );
    await tester.sendEventToBinding(
      PointerUpEvent(
        pointer: 23,
        kind: PointerDeviceKind.stylus,
        position: top + const Offset(180, 50),
      ),
    );
    final ink = Stroke.fromJson(page.strokes.single.toJson());
    expect(ink.pressureSensitive, isTrue);
    expect(ink.points.map((point) => point.p), [0.1, 1.0]);

    await tester.runAsync(() async {
      final recording = ui.PictureRecorder();
      paintInkStrokes(Canvas(recording), [ink]);
      final picture = recording.endRecording();
      final image = await picture.toImage(220, 120);
      final pixels = (await image.toByteData())!;
      int coverage(int x) => List.generate(
        120,
        (y) => pixels.getUint8((y * 220 + x) * 4 + 3),
      ).where((alpha) => alpha > 127).length;
      expect(coverage(30), lessThan(coverage(170)));
      image.dispose();
      picture.dispose();
    });
  });

  testWidgets(
    'dark practice defaults to white, with direct and collapsed tool controls',
    (tester) async {
      final store = AppStore()
        ..themeMode = ThemeMode.dark
        ..penColor = Colors.blue;
      await tester.pumpWidget(ZenGraphApp(store: store));
      await tester.tap(find.text('Empezar a escribir'));
      await tester.pumpAndSettle();
      InkCanvas canvas() =>
          tester.widget<InkCanvas>(find.byType(InkCanvas).first);
      expect(canvas().color, Colors.white);
      expect(canvas().tool, InkTool.pen);
      await tester.tap(find.byTooltip('Goma'));
      await tester.pumpAndSettle();
      expect(canvas().tool, InkTool.eraser);
      await tester.tap(find.byTooltip('Lápiz'));
      await tester.pumpAndSettle();
      expect(canvas().tool, InkTool.pen);
      await tester.tap(find.byTooltip('Goma'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ocultar herramientas'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Cambiar a lápiz'));
      await tester.pumpAndSettle();
      expect(canvas().tool, InkTool.pen);
      await tester.tap(find.byTooltip('Cambiar a goma'));
      await tester.pumpAndSettle();
      expect(canvas().tool, InkTool.eraser);
    },
  );

  testWidgets('finger drawing can be enabled from the first rejected touch', (
    tester,
  ) async {
    final store = AppStore();
    await tester.pumpWidget(ZenGraphApp(store: store));
    await tester.tap(find.text('Empezar a escribir'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(400, 150), const Offset(55, 20));
    await tester.pumpAndSettle();
    expect(store.notes.first.strokeCount, 0);
    await tester.tap(find.text('Usar dedo'));
    await tester.pumpAndSettle();
    expect(store.stylusOnly, isFalse);
    await tester.dragFrom(const Offset(400, 150), const Offset(55, 20));
    await tester.pumpAndSettle();
    expect(store.notes.first.strokeCount, 1);
  });

  test(
    'export switches only white and black between opposite paper themes',
    () {
      const lightPaper = SheetExportOptions(
        background: SheetBackground.light,
        darkTheme: true,
        includeGuide: false,
        includeInk: true,
      );
      const darkPaper = SheetExportOptions(
        background: SheetBackground.dark,
        darkTheme: false,
        includeGuide: false,
        includeInk: true,
      );
      const blue = Color(0xFF2F6FED);
      expect(lightPaper.inkColor(Colors.white), const Color(0xFF1F1F29));
      expect(darkPaper.inkColor(const Color(0xFF1F1F29)), Colors.white);
      expect(darkPaper.inkColor(Colors.black), Colors.white);
      expect(lightPaper.inkColor(blue), blue);
    },
  );

  testWidgets(
    'exports preserve the drawn color and optional paper and guides',
    (tester) async {
      final page = NotePage(
        guideSize: 29,
        guidePattern: 'Ondas',
        practiceRows: 8,
        strokes: [
          Stroke(
            points: [const StrokePoint(100, 50, 1)],
            color: 0xFFFFFFFF,
            width: 6,
          ),
        ],
      );
      await tester.runAsync(() async {
        Future<List<int>> pixel(
          SheetExportOptions options,
          int x,
          int y,
        ) async {
          final codec = await ui.instantiateImageCodec(
            await renderSheetPng(page, options, fullPage: true),
          );
          final image = (await codec.getNextFrame()).image;
          final data = (await image.toByteData())!;
          final index = (y * image.width + x) * 4;
          final color = List.generate(
            4,
            (channel) => data.getUint8(index + channel),
          );
          image.dispose();
          codec.dispose();
          return color;
        }

        const dark = SheetExportOptions(
          background: SheetBackground.dark,
          includeInk: true,
          includeGuide: false,
          darkTheme: true,
        );
        expect(await pixel(dark, 0, 0), [25, 37, 33, 255]);
        expect(await pixel(dark, 200, 100), [255, 255, 255, 255]);
        const transparent = SheetExportOptions(
          background: SheetBackground.none,
          includeInk: true,
          includeGuide: false,
          darkTheme: true,
        );
        expect(await pixel(transparent, 0, 0), [0, 0, 0, 0]);
        expect(await pixel(transparent, 200, 100), [255, 255, 255, 255]);
        const guides = SheetExportOptions(
          background: SheetBackground.none,
          includeInk: false,
          includeGuide: true,
          darkTheme: false,
        );
        expect(await pixel(guides, 88, 88), isNot([0, 0, 0, 0]));
        expect(await pixel(guides, 200, 100), [0, 0, 0, 0]);
      });
    },
  );

  test('legacy notes keep plain pages', () {
    final page = NotePage.fromJson({'text': 'Una nota anterior', 'paper': 0});
    expect(page.text, 'Una nota anterior');
    expect(page.isPractice, isFalse);
  });
}
