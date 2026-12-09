import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../models.dart';
import '../music/global.dart';
import '../music/library.dart';
import '../store.dart';
import '../widgets/ink_canvas.dart';
import '../widgets/practice_sheet.dart';
import 'editor_screen.dart';
import 'practice_sound.dart';

enum PracticeMode { strokes, letters, text }

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.store});

  final AppStore store;

  void _open(BuildContext context, Note note) {
    final trackId = store.practiceSound;
    final track = trackId == null ? null : trackById(trackId);
    if (track != null && (music.track?.id != track.id || !music.playing)) {
      music.play(track);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditorScreen(store: store, note: note),
      ),
    );
  }

  Future<void> _configure(BuildContext context, PracticeMode mode) async {
    final draft = await Navigator.of(context)
        .push<(String, List<NotePage>, double)>(
          MaterialPageRoute(builder: (_) => _PracticeSetup(mode: mode)),
        );
    if (!context.mounted || draft == null) return;
    _open(
      context,
      store.createNote(title: draft.$1, pages: draft.$2, zenZoom: draft.$3),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final recent = store.notes.where((note) => note.isPractice).firstOrNull;
    final welcome = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Un momento para escribir',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                    height: 1.08,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Elige un sonido y practica caligrafía a tu ritmo.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 18),
                ExcludeSemantics(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.30),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.center,
                      child: Text(
                        'Calma',
                        style: practiceStyle(58, colors.onPrimaryContainer),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => _open(
                    context,
                    store.createNote(
                      title: 'Ondas',
                      pages: [
                        NotePage(
                          guideSize: 29,
                          guidePattern: 'Ondas',
                          copySheet: true,
                          practiceRows: 8,
                          guideOpacity: 0.88,
                        ),
                      ],
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Empezar a escribir'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        AnimatedBuilder(
          animation: music,
          builder: (context, _) => OutlinedButton.icon(
            onPressed: () => openPracticeSound(context, store),
            icon: Icon(
              music.playing ? Icons.graphic_eq : Icons.headphones_outlined,
            ),
            label: Text(
              music.track?.title ??
                  (store.practiceSound == null
                      ? 'Elegir sonido'
                      : trackById(store.practiceSound!)?.title ??
                            'Elegir sonido'),
            ),
          ),
        ),
      ],
    );
    final choices = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (recent != null) ...[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 44,
                  height: 48,
                  child: InkThumbnail(
                    page:
                        recent.pages[recent.practicePage.clamp(
                          0,
                          recent.pages.length - 1,
                        )],
                  ),
                ),
              ),
              title: const Text('Continuar'),
              subtitle: Text(
                recent.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.arrow_forward_rounded),
              onTap: () => _open(context, recent),
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          'Elige tu práctica',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (final (mode, icon, title, subtitle) in const [
          (
            PracticeMode.strokes,
            Icons.gesture,
            'Trazos',
            'Ondas, bucles y otros movimientos',
          ),
          (
            PracticeMode.letters,
            Icons.text_fields,
            'Letras',
            'Mayúsculas y minúsculas',
          ),
          (
            PracticeMode.text,
            Icons.notes,
            'Mi texto',
            'Pega un texto o abre un archivo .txt',
          ),
        ]) ...[
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 9,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: colors.onPrimaryContainer),
              ),
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _configure(context, mode),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/branding/icon.png',
                width: 30,
                height: 30,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: 10),
            const Text('ZenGraph'),
          ],
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: LayoutBuilder(
            builder: (context, bounds) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                if (bounds.maxWidth >= 820)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: welcome),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: choices),
                    ],
                  )
                else ...[
                  welcome,
                  const SizedBox(height: 22),
                  choices,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PracticeSetup extends StatefulWidget {
  const _PracticeSetup({required this.mode});
  final PracticeMode mode;

  @override
  State<_PracticeSetup> createState() => _PracticeSetupState();
}

class _PracticeSetupState extends State<_PracticeSetup> {
  final _text = TextEditingController();
  String _pattern = 'Ondas';
  String _letter = 'a';
  bool _upper = false;
  bool _words = false;
  static const _examples = [
    'agua',
    'brisa',
    'calma',
    'día',
    'eco',
    'flor',
    'gota',
    'hoja',
    'isla',
    'jazmín',
    'kiwi',
    'luna',
    'mar',
    'nube',
    'ñandú',
    'ola',
    'papel',
    'quietud',
    'río',
    'sol',
    'tinta',
    'uva',
    'valle',
    'web',
    'xilófono',
    'yema',
    'zorzal',
  ];
  static const _alphabet = 'abcdefghijklmnñopqrstuvwxyz';
  bool _grid = false;
  PracticeLayout _layout = PracticeLayout.boxes;
  final Set<PracticeTextBand> _textBands = {...PracticeTextBand.values};
  bool _zen = false;
  double _zenZoom = 1.0;
  static const _bandLabels = {
    PracticeTextBand.model: 'Modelo',
    PracticeTextBand.trace: 'Repaso',
    PracticeTextBand.dotted: 'Repaso punteado',
    PracticeTextBand.blank: 'Líneas vacías',
  };
  int _rows = 8;
  int _columns = 3;
  bool _includeTrace = true;

  int get _minColumns =>
      widget.mode == PracticeMode.strokes ? (_includeTrace ? 3 : 2) : 1;
  Timer? _previewTimer;
  double _size = 29;
  List<NotePage> _pages = [];

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _refresh() {
    final paper = _grid ? PaperStyle.grid : PaperStyle.blank;
    _pages = switch (widget.mode) {
      PracticeMode.strokes || PracticeMode.letters => [_repeatedPractice()],
      PracticeMode.text when _text.text.trim().isEmpty => [],
      PracticeMode.text when _zen => zenPractice(
        _text.text,
        _size,
        PracticeTextBand.values.firstWhere(_textBands.contains),
      ),
      PracticeMode.text => paginatePractice(
        _text.text,
        _size,
        dotted: false,
        paper: paper,
        textBands: _textBands,
      ),
    };
  }

  NotePage _repeatedPractice() {
    final strokes = widget.mode == PracticeMode.strokes;
    final example = _examples[_alphabet.indexOf(_letter)];
    final token = _words
        ? (_upper
              ? '${example[0].toUpperCase()}${example.substring(1)}'
              : example)
        : (_upper ? _letter.toUpperCase() : _letter);
    return NotePage(
      text: strokes ? '' : token,
      guidePattern: strokes ? _pattern : null,
      guideSize: strokes || _words ? 29 : 39,
      guideOpacity: 0.88,
      copySheet: true,
      practiceRows: _rows,
      practiceColumns: _columns,
      includeTraceColumn: !strokes || _includeTrace,
      practiceLayout: _layout,
    );
  }

  void _update(VoidCallback edit) {
    _previewTimer?.cancel();
    setState(() {
      edit();
      _refresh();
    });
  }

  void _schedulePreview(String _) {
    _previewTimer?.cancel();
    _previewTimer = Timer(
      const Duration(milliseconds: 250),
      () => _update(() {}),
    );
  }

  Future<void> _import() async {
    try {
      final file = await openFile(
        acceptedTypeGroups: [
          const XTypeGroup(
            label: 'Texto',
            extensions: ['txt'],
            mimeTypes: ['text/plain'],
          ),
        ],
      );
      if (!mounted || file == null) return;
      if (await file.length() > 120004) {
        throw const FormatException('El archivo es demasiado grande.');
      }
      final contents = utf8.decode(await file.readAsBytes());
      const maxLength = 30000;
      if (contents.length > maxLength) {
        throw const FormatException(
          'El texto debe tener hasta 30.000 caracteres.',
        );
      }
      if (!mounted) return;
      _update(() => _text.text = contents.replaceFirst(RegExp(r'^\uFEFF'), ''));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No se pudo abrir el texto. Usa un archivo .txt UTF-8 de hasta 30.000 caracteres.',
          ),
        ),
      );
    }
  }

  String get _title => switch (widget.mode) {
    PracticeMode.strokes => _pattern,
    PracticeMode.letters => 'Letra ${_upper ? _letter.toUpperCase() : _letter}',
    PracticeMode.text =>
      _text.text.trim().split(RegExp(r'\s+')).take(7).join(' '),
  };

  Widget _countField(
    String label,
    int selected,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) => DropdownButtonFormField<int>(
    key: ValueKey((label, min)),
    initialValue: selected,
    decoration: InputDecoration(labelText: label),
    items: [
      for (var number = min; number <= max; number++)
        DropdownMenuItem(value: number, child: Text('$number')),
    ],
    onChanged: (value) => onChanged(value!),
  );

  @override
  Widget build(BuildContext context) {
    final mode = widget.mode;
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (mode) {
          PracticeMode.strokes => 'Trazos',
          PracticeMode.letters => 'Letras',
          PracticeMode.text => 'Mi texto',
        }),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Center(
          heightFactor: 1,
          child: FilledButton(
            onPressed: _pages.isEmpty
                ? null
                : () {
                    _refresh();
                    if (_pages.isNotEmpty) {
                      Navigator.pop(context, (
                        _title,
                        _pages,
                        _zen ? _zenZoom : 1.0,
                      ));
                    }
                  },
            child: const Text('Abrir hoja de práctica'),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (mode == PracticeMode.strokes)
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 8.0;
                    final colors = Theme.of(context).colorScheme;
                    final columns = (constraints.maxWidth / 106).floor().clamp(
                      1,
                      5,
                    );
                    final width =
                        (constraints.maxWidth - (columns - 1) * gap) / columns;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final entry in practicePatterns.entries)
                          Semantics(
                            button: true,
                            selected: _pattern == entry.key,
                            child: SizedBox(
                              width: width,
                              child: Material(
                                color: _pattern == entry.key
                                    ? colors.primaryContainer
                                    : colors.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: _pattern == entry.key
                                        ? colors.primary
                                        : colors.outlineVariant,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () =>
                                      _update(() => _pattern = entry.key),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      8,
                                      10,
                                      8,
                                      8,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CustomPaint(
                                          size: const Size(90, 30),
                                          painter: PracticePatternPreview(
                                            entry.value,
                                            _pattern == entry.key
                                                ? colors.onPrimaryContainer
                                                : colors.onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          entry.key,
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              if (mode == PracticeMode.strokes) ...[
                const SizedBox(height: 12),
                const CheckboxListTile(
                  title: Text('Modelo'),
                  value: true,
                  onChanged: null,
                ),
                CheckboxListTile(
                  title: const Text('Repaso'),
                  value: _includeTrace,
                  onChanged: (selected) => _update(() {
                    _includeTrace = selected ?? true;
                    _columns = _columns.clamp(_minColumns, 8);
                  }),
                ),
                const CheckboxListTile(
                  title: Text('Repaso punteado'),
                  value: true,
                  onChanged: null,
                ),
              ],
              if (mode == PracticeMode.letters) ...[
                SwitchListTile(
                  title: const Text('Mayúsculas'),
                  value: _upper,
                  onChanged: (value) => _update(() => _upper = value),
                ),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final letter in 'abcdefghijklmnñopqrstuvwxyz'.split(
                      '',
                    ))
                      ChoiceChip(
                        label: Text(_upper ? letter.toUpperCase() : letter),
                        selected: _letter == letter,
                        onSelected: (_) => _update(() => _letter = letter),
                      ),
                  ],
                ),
              ],
              if (mode == PracticeMode.letters)
                SwitchListTile(
                  title: const Text('Practicar palabras'),
                  value: _words,
                  onChanged: (value) => _update(() => _words = value),
                ),
              if (mode == PracticeMode.text) ...[
                TextField(
                  controller: _text,
                  minLines: 4,
                  maxLines: 7,
                  maxLength: 30000,
                  decoration: const InputDecoration(
                    labelText: 'Tu texto',
                    alignLabelWithHint: true,
                  ),
                  onChanged: _schedulePreview,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _import,
                    icon: const Icon(Icons.file_open_outlined),
                    label: const Text('Abrir archivo .txt'),
                  ),
                ),
                if (!_zen)
                  DropdownButtonFormField<double>(
                    initialValue: _size,
                    decoration: const InputDecoration(
                      labelText: 'Tamaño de letra',
                    ),
                    items: const [
                      DropdownMenuItem(value: 23, child: Text('Pequeño')),
                      DropdownMenuItem(value: 29, child: Text('Mediano')),
                      DropdownMenuItem(value: 37, child: Text('Grande')),
                    ],
                    onChanged: (value) => _update(() => _size = value!),
                  ),
              ],
              const SizedBox(height: 12),
              if (mode == PracticeMode.text) ...[
                SwitchListTile(
                  title: const Text('Modo Zen'),
                  subtitle: const Text(
                    'Una palabra centrada a la vez, con la primera guía marcada.',
                  ),
                  value: _zen,
                  onChanged: (value) => _update(() => _zen = value),
                ),
                if (_zen) ...[
                  ZenSizeSlider(
                    value: _zenZoom,
                    onChanged: (value) => setState(() => _zenZoom = value),
                  ),
                  if (_pages.isNotEmpty)
                    SizedBox(
                      height: 186,
                      child: PracticeSheet(
                        page: _pages.first,
                        zenPreviewZoom: _zenZoom,
                      ),
                    ),
                ],
                for (final band in PracticeTextBand.values)
                  CheckboxListTile(
                    title: Text(_bandLabels[band]!),
                    value: _textBands.contains(band),
                    onChanged:
                        (band == PracticeTextBand.blank && _zen) ||
                            (band != PracticeTextBand.blank &&
                                _textBands.contains(band) &&
                                _textBands
                                        .where(
                                          (item) =>
                                              item != PracticeTextBand.blank,
                                        )
                                        .length ==
                                    1)
                        ? null
                        : (selected) => _update(() {
                            if (selected == true) {
                              _textBands.add(band);
                            } else {
                              _textBands.remove(band);
                            }
                          }),
                  ),
                const Text('Mantén al menos una guía marcada.'),
                if (!_zen)
                  SwitchListTile(
                    title: const Text('Cuadrícula'),
                    value: _grid,
                    onChanged: (value) => _update(() => _grid = value),
                  ),
              ] else ...[
                const SizedBox(height: 14),
                DropdownButtonFormField<PracticeLayout>(
                  initialValue: _layout,
                  decoration: const InputDecoration(
                    labelText: 'Formato de hoja',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: PracticeLayout.boxes,
                      child: Text('Recuadros'),
                    ),
                    DropdownMenuItem(
                      value: PracticeLayout.lines,
                      child: Text('Renglones'),
                    ),
                  ],
                  onChanged: (value) => _update(() => _layout = value!),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _countField(
                        'Filas',
                        _rows,
                        2,
                        16,
                        (value) => _update(() => _rows = value),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _countField(
                        'Columnas',
                        _columns,
                        _minColumns,
                        8,
                        (value) => _update(() => _columns = value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              if (_pages.isNotEmpty) ...[
                Text(
                  mode == PracticeMode.text
                      ? (_zen
                            ? 'Usa los botones anterior y siguiente para cambiar de palabra.'
                            : 'Cada renglón usa las guías que marcaste, en ese orden.')
                      : '''${_rows} filas · ${_columns} ${_columns == 1 ? 'columna' : 'columnas'}
1. Modelo${_includeTrace && _columns >= 2 ? ' · 2. Repaso' : ''}${_columns >= (_includeTrace ? 3 : 2) ? ' · ${_includeTrace ? 3 : 2}${_columns > (_includeTrace ? 3 : 2) ? ' en adelante' : ''}. Repaso punteado' : ''}''',
                ),
                const SizedBox(height: 10),
                Text(
                  _zen
                      ? 'Vista previa · ${_pages.length} ${_pages.length == 1 ? 'palabra' : 'palabras'}'
                      : 'Vista previa · ${_pages.length} ${_pages.length == 1 ? 'página' : 'páginas'}',
                ),
                const SizedBox(height: 8),
                if (!_zen)
                  AspectRatio(
                    aspectRatio: practiceSize.aspectRatio,
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: PracticeSheet(page: _pages.first),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
