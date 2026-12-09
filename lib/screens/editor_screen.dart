import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;

import '../models.dart';
import '../music/global.dart';
import '../store.dart';
import '../theme.dart';
import '../util/export_file.dart';
import '../util/fullscreen.dart';
import '../widgets/ink_canvas.dart';
import '../widgets/confirm.dart';
import '../widgets/editor_toolbar.dart';
import '../widgets/note_dialogs.dart';
import '../widgets/practice_sheet.dart';
import '../util/sheet_export.dart';
import 'practice_sound.dart';

/// Infinite-canvas editor: pages are unbounded surfaces you pan and zoom.
/// Only a stylus draws by default; fingers are reserved for navigation.
class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.store,
    required this.note,
    this.initialTool = InkTool.pen,
  });

  final AppStore store;
  final Note note;
  final InkTool initialTool;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const _palette = <Color>[
    PaperColors.defaultInk,
    Color(0xFF2F6FED),
    Color(0xFFD93A5B),
    Color(0xFF0F766E),
    Color(0xFFE0873A),
    Color(0xFF7C3AED),
    Colors.white,
  ];

  /// Side of the addressable world, in logical units. At the minimum zoom this
  /// is several screens in every direction; the grid is drawn per viewport, so
  /// the size costs nothing to render.
  static const double _worldExtent = 24000;
  static const Offset _origin = Offset(_worldExtent / 2, _worldExtent / 2);

  late final PageController _pages;
  final TransformationController _transform = TransformationController();
  final List<String> _history = <String>[];
  int _hPos = -1;
  int _index = 0;
  bool _exporting = false;
  bool _drawing = false;
  bool _fullscreen = false;
  bool _pillWasCollapsed = false;
  bool _hintShown = false;
  late InkTool _tool = widget.initialTool;
  Color? _selectedColor;
  late double _width = widget.store.penWidth;
  Timer? _saveTimer;

  Note get note => widget.note;
  NotePage get _page => note.pages[_index];

  @override
  void initState() {
    super.initState();
    _index = note.practicePage.clamp(0, note.pages.length - 1);
    _pages = PageController(initialPage: _index);
    _pushHistory();
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _pages.dispose();
    _transform.dispose();
    if (_fullscreen) {
      // Fire and forget: the editor is going away and the system chrome must return.
      applyFullscreen(false);
    }
    super.dispose();
  }

  Future<void> _setFullscreen(bool value) async {
    if (_fullscreen == value) return;
    _pillWasCollapsed = widget.store.toolbarCollapsed;
    setState(() => _fullscreen = value);
    await applyFullscreen(value);
    // Immersive mode also trims the pill to its handle so only the canvas shows.
    widget.store.setToolbarCollapsed(value ? true : _pillWasCollapsed);
  }

  // ------------------------------------------------------------- history
  String _snapshot() => jsonEncode(note.pages.map((p) => p.toJson()).toList());

  void _pushHistory() {
    final snap = _snapshot();
    if (_hPos >= 0 && _history[_hPos] == snap) return;
    _history.removeRange(_hPos + 1, _history.length);
    _history.add(snap);
    if (_history.length > 60) _history.removeAt(0);
    _hPos = _history.length - 1;
  }

  void _restore(String snap) {
    final list = (jsonDecode(snap) as List)
        .map((e) => NotePage.fromJson(e as Map<String, dynamic>))
        .toList();
    setState(() {
      note.pages = list;
      if (_index >= note.pages.length) _index = note.pages.length - 1;
      if (note.isPractice) note.practicePage = _index;
    });
    _scheduleSave();
  }

  void _undo() {
    if (_hPos <= 0) return;
    _hPos--;
    _restore(_history[_hPos]);
  }

  void _redo() {
    if (_hPos >= _history.length - 1) return;
    _hPos++;
    _restore(_history[_hPos]);
  }

  // --------------------------------------------------------------- saving
  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted && widget.store.noteById(note.id) != null)
        widget.store.touch(note);
    });
  }

  void _commitInk() {
    _pushHistory();
    _scheduleSave();
    setState(() {});
  }

  void _hintStylusOnly() {
    if (_hintShown || !mounted) return;
    _hintShown = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Solo el lápiz dibuja. Con dos dedos haces zoom.'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Usar dedo',
          onPressed: () => _setStylusOnly(false),
        ),
      ),
    );
  }

  void _setStylusOnly(bool value) {
    setState(() => _hintShown = false);
    widget.store.setStylusOnly(value);
  }

  void _resetZoom() => _transform.value = Matrix4.identity();

  // --------------------------------------------------------------- pages
  void _addPage() {
    setState(() {
      note.pages.add(
        NotePage(
          paper: _page.isPractice ? _page.paper : widget.store.defaultPaper,
          guideSize: _page.guideSize,
          copySheet: _page.copySheet,
          textBands: _page.textBands,
          text: _page.practiceRows == null ? '' : _page.text,
          guidePattern: _page.practiceRows == null ? null : _page.guidePattern,
          guideDots: _page.guideDots,
          practiceRows: _page.practiceRows,
          practiceColumns: _page.practiceColumns,
          includeTraceColumn: _page.includeTraceColumn,
          practiceLayout: _page.practiceLayout,
          practiceFill: _page.practiceFill,
          guideOpacity: _page.guideOpacity,
        ),
      );
      _index = note.pages.length - 1;
    });
    _pushHistory();
    _scheduleSave();
    _resetZoom();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients) _pages.jumpToPage(_index);
    });
  }

  Future<void> _deletePage() async {
    if (note.pages.length <= 1) return;
    final ok = await confirmDestructive(
      context,
      title: 'Borrar página',
      message:
          'Se eliminarán los trazos de esta página (${_index + 1} de ${note.pages.length}). '
          'No se puede deshacer.',
      confirmLabel: 'Borrar página',
    );
    if (!ok || !mounted) return;
    setState(() {
      note.pages.removeAt(_index);
      if (_index >= note.pages.length) _index = note.pages.length - 1;
      if (note.isPractice) note.practicePage = _index;
    });
    _pushHistory();
    _scheduleSave();
    _resetZoom();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients) _pages.jumpToPage(_index);
    });
  }

  // -------------------------------------------------------------- export
  Future<void> _clearPracticeInk() async {
    final page = _page;
    final confirmed = await confirmDestructive(
      context,
      title: 'Limpiar la tinta',
      message: 'Se borrarán los trazos de esta hoja. La guía y las demás páginas se conservan.',
      confirmLabel: 'Limpiar',
    );
    if (!mounted || !confirmed) return;
    setState(() => page.strokes = []);
    _pushHistory();
    _scheduleSave();
  }

  Future<void> _adjustZenSize() async {
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, updateDialog) => AlertDialog(
          title: const Text('Tamaño en Modo Zen'),
          content: ZenSizeSlider(
            value: note.zenZoom,
            onChanged: (value) {
              updateDialog(() => note.zenZoom = value);
              setState(() {});
              _resetZoom();
              _scheduleSave();
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Listo'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _adjustGuide() async {
    final page = _page;
    var value = page.guideOpacity.clamp(0.0, 1.0);
    final opacity = await showDialog<double>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Visibilidad de la guía'),
          content: Slider(
            value: value,
            divisions: 10,
            label: value == 0 ? 'Oculta' : '${(value * 100).round()} %',
            onChanged: (next) => setDialogState(() => value = next),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, 0.0),
              child: const Text('Ocultar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, value),
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || opacity == null) return;
    setState(() => page.guideOpacity = opacity);
    _pushHistory();
    _scheduleSave();
  }

  Future<void> _exportSheet({required bool pdf, bool guide = false}) async {
    if (_exporting) return;
    final messenger = ScaffoldMessenger.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final currentPage = _page;
    final number = _index + 1;
    final hasInk = pdf ? note.strokeCount > 0 : currentPage.strokes.isNotEmpty;
    final hasGuides = pdf
        ? note.pages.any(
            (page) => page.isPractice || page.paper != PaperStyle.blank,
          )
        : currentPage.isPractice || currentPage.paper != PaperStyle.blank;
    var background = dark ? SheetBackground.dark : SheetBackground.light;
    var includeInk = hasInk && (!pdf || !guide);
    var includeGuide =
        hasGuides && (guide || (!pdf && currentPage.guideOpacity > 0));
    final options = await showDialog<SheetExportOptions>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(pdf ? 'Exportar PDF' : 'Exportar PNG'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                title: const Text('Incluir tinta'),
                contentPadding: EdgeInsets.zero,
                value: includeInk,
                onChanged: hasInk
                    ? (value) => update(() => includeInk = value!)
                    : null,
              ),
              CheckboxListTile(
                title: const Text('Incluir guías'),
                contentPadding: EdgeInsets.zero,
                value: includeGuide,
                onChanged: hasGuides
                    ? (value) => update(() => includeGuide = value!)
                    : null,
              ),
              DropdownButtonFormField<SheetBackground>(
                initialValue: background,
                decoration: const InputDecoration(labelText: 'Fondo'),
                items: const [
                  DropdownMenuItem(
                    value: SheetBackground.light,
                    child: Text('Claro'),
                  ),
                  DropdownMenuItem(
                    value: SheetBackground.dark,
                    child: Text('Oscuro'),
                  ),
                  DropdownMenuItem(
                    value: SheetBackground.none,
                    child: Text('Sin fondo'),
                  ),
                ],
                onChanged: (value) => update(() => background = value!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed:
                  includeInk ||
                      includeGuide ||
                      background != SheetBackground.none
                  ? () => Navigator.pop(
                      context,
                      SheetExportOptions(
                        background: background,
                        includeGuide: includeGuide,
                        includeInk: includeInk,
                        darkTheme: dark,
                      ),
                    )
                  : null,
              child: const Text('Exportar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || options == null || _exporting) return;
    _exporting = true;
    try {
      final result = pdf
          ? await savePracticePdf(note, options)
          : await saveExport(
              await renderSheetPng(
                NotePage.fromJson(currentPage.toJson()),
                options,
              ),
              'zengraph-${note.id}-p$number.png',
            );
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(result)));
    } catch (error) {
      if (mounted)
        messenger.showSnackBar(
          SnackBar(content: Text('No se pudo exportar: $error')),
        );
    } finally {
      _exporting = false;
    }
  }

  Future<void> _renameNote() async {
    final title = await showRenameNoteDialog(context, note.title);
    if (title == null || !mounted) return;
    widget.store.renameNote(note, title);
    setState(() {});
  }

  Future<void> _editTags() async {
    final tags = await showTagsDialog(
      context,
      initial: note.tags,
      suggestions: widget.store.allTags,
    );
    if (tags == null || !mounted) return;
    widget.store.setTags(note, tags);
    setState(() {});
  }

  Future<void> _moveToFolder() async {
    final store = widget.store;
    final choice = await showFolderPickerDialog(
      context,
      folders: store.folders,
      currentId: note.folderId,
    );
    if (choice == null) return;
    store.moveToFolder(note, choice == kNoFolder ? null : choice);
    setState(() {});
  }

  Future<void> _pickPaper() async {
    final selected = await showPaperPicker(context, _page.paper);
    if (selected == null) return;
    setState(() => _page.paper = selected);
    _pushHistory();
    _scheduleSave();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = widget.store;
    final penColor =
        _selectedColor ?? store.penColorFor(Theme.of(context).brightness);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop &&
            _saveTimer?.isActive == true &&
            store.noteById(note.id) != null) {
          _saveTimer?.cancel();
          store.touch(note);
        }
      },
      child: Scaffold(
        appBar: _fullscreen
            ? null
            : AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () {
                    store.touch(note);
                    Navigator.pop(context);
                  },
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: () => _renameNote(),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              note.title.isEmpty
                                  ? store.nextTitle()
                                  : note.title,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            Icons.edit_outlined,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${note.strokeCount == 0 ? 'Sin trazos' : '${note.strokeCount} trazos'} · ${note.isPractice ? 'Caligrafía' : 'lienzo infinito'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                actions: [
                  if (_page.zenWord)
                    IconButton(
                      tooltip: 'Tamaño de palabra',
                      icon: const Icon(Icons.format_size_rounded),
                      onPressed: _adjustZenSize,
                    ),
                  IconButton(
                    tooltip: 'Pantalla completa',
                    icon: const Icon(Icons.fullscreen_rounded),
                    onPressed: () => _setFullscreen(true),
                  ),
                  IconButton(
                    tooltip: 'Deshacer',
                    onPressed: _hPos > 0 ? _undo : null,
                    icon: const Icon(Icons.undo_rounded),
                  ),
                  IconButton(
                    tooltip: 'Rehacer',
                    onPressed: _hPos < _history.length - 1 ? _redo : null,
                    icon: const Icon(Icons.redo_rounded),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (value) async {
                      switch (value) {
                        case 'clear-practice':
                          await _clearPracticeInk();
                        case 'guide':
                          await _adjustGuide();
                        case 'pdf-guide':
                          await _exportSheet(pdf: true, guide: true);
                        case 'pdf-ink':
                          await _exportSheet(pdf: true);
                        case 'export':
                          await _exportSheet(pdf: false);
                        case 'rename':
                          await _renameNote();
                        case 'tags':
                          await _editTags();
                        case 'folder':
                          await _moveToFolder();
                        case 'paper':
                          await _pickPaper();
                        case 'zoom':
                          _resetZoom();
                        case 'duplicate':
                          store.duplicateNote(note);
                          if (mounted) Navigator.pop(context);
                        case 'favorite':
                          store.toggleFavorite(note);
                          setState(() {});
                        case 'delete':
                          final ok = await confirmDestructive(
                            context,
                            title: 'Eliminar nota',
                            message:
                                '«${note.title}» y todos sus trazos se borrarán. No se puede deshacer.',
                          );
                          if (!ok) return;
                          store.deleteNote(note.id);
                          if (mounted) Navigator.pop(context);
                      }
                    },
                    itemBuilder: (context) => [
                      if (_page.isPractice)
                        const PopupMenuItem(
                          value: 'guide',
                          child: Text('Visibilidad de la guía'),
                        ),
                      if (_page.isPractice && _page.strokes.isNotEmpty)
                        const PopupMenuItem(
                          value: 'clear-practice',
                          child: Text('Limpiar la tinta de esta hoja'),
                        ),
                      if (note.isPractice) ...[
                        const PopupMenuItem(
                          value: 'pdf-guide',
                          child: Text('PDF · hoja de práctica'),
                        ),
                        const PopupMenuItem(
                          value: 'pdf-ink',
                          child: Text('PDF · mi escritura'),
                        ),
                      ],
                      const PopupMenuItem(
                        value: 'rename',
                        child: ListTile(
                          leading: Icon(
                            Icons.drive_file_rename_outline_rounded,
                          ),
                          title: Text('Renombrar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'tags',
                        child: ListTile(
                          leading: Icon(Icons.sell_outlined),
                          title: Text('Categorías'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'folder',
                        child: ListTile(
                          leading: Icon(Icons.folder_outlined),
                          title: Text('Mover a carpeta'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'export',
                        child: ListTile(
                          leading: Icon(Icons.ios_share_rounded),
                          title: Text('Exportar PNG'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'paper',
                        child: ListTile(
                          leading: Icon(Icons.texture_rounded),
                          title: Text('Fondo del lienzo'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'zoom',
                        child: ListTile(
                          leading: Icon(Icons.zoom_out_map_rounded),
                          title: Text('Restablecer zoom'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'favorite',
                        child: ListTile(
                          leading: Icon(
                            note.favorite
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                          ),
                          title: Text(
                            note.favorite
                                ? 'Quitar de favoritas'
                                : 'Marcar favorita',
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: ListTile(
                          leading: Icon(Icons.copy_all_outlined),
                          title: Text('Duplicar'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline_rounded),
                          title: Text('Eliminar nota'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                ],
              ),
        body: CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () =>
                _setFullscreen(false),
          },
          child: Focus(
            autofocus: true,
            child: Stack(
              children: [
                Positioned.fill(
                  child: PageView.builder(
                    controller: _pages,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: note.pages.length,
                    onPageChanged: (i) {
                      setState(() => _index = i);
                      if (note.isPractice) {
                        note.practicePage = i;
                        _scheduleSave();
                      }
                      _resetZoom();
                    },
                    itemBuilder: (context, i) => _InfinitePage(
                      page: note.pages[i],
                      zenZoom: note.zenZoom,
                      active: i == _index,
                      tool: _tool,
                      color: penColor,
                      width: _width,
                      stylusOnly: store.stylusOnly,
                      transform: _transform,
                      onTouchRejected: _hintStylusOnly,
                      onMultiTouch: (value) {},
                      onStrokeActive: (active) {
                        if (_drawing == active) return;
                        setState(() => _drawing = active);
                      },
                      onCommit: _commitInk,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.paddingOf(context).bottom,
                  child: IgnorePointer(
                    ignoring: _drawing,
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      offset: _drawing ? const Offset(0, 1.4) : Offset.zero,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _drawing ? 0 : 1,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
                              child: AnimatedBuilder(
                                animation: music,
                                builder: (context, _) => EditorToolbar(
                                  tool: _tool,
                                  color: penColor,
                                  width: _width,
                                  palette: _palette,
                                  stylusOnly: store.stylusOnly,
                                  expanded: !store.toolbarCollapsed,
                                  onExpand: () =>
                                      store.setToolbarCollapsed(false),
                                  onCollapse: () =>
                                      store.setToolbarCollapsed(true),
                                  onTool: (t) => setState(() => _tool = t),
                                  onColor: (c) =>
                                      setState(() => _selectedColor = c),
                                  onWidth: (w) => setState(() => _width = w),
                                  onStylusOnly: _setStylusOnly,
                                  onAddPage: _page.zenWord ? null : _addPage,
                                  onDeletePage:
                                      !_page.zenWord && note.pages.length > 1
                                      ? _deletePage
                                      : null,
                                  onPaper: _pickPaper,
                                  onResetZoom: _resetZoom,
                                  pageLabel:
                                      '${_index + 1}/${note.pages.length}',
                                  pageCount: note.pages.length,
                                  zenWords: _page.zenWord,
                                  onPrev: _index > 0
                                      ? () {
                                          _pages.previousPage(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            curve: Curves.easeOut,
                                          );
                                        }
                                      : null,
                                  playing: music.playing,
                                  hasTrack: music.hasTrack,
                                  onToggleMusic: music.toggle,
                                  onNextTrack: music.next,
                                  onOpenMusic: () =>
                                      openPracticeSound(context, store),
                                  onFullscreen: () => _setFullscreen(true),
                                  onNext: _index < note.pages.length - 1
                                      ? () {
                                          _pages.nextPage(
                                            duration: const Duration(
                                              milliseconds: 220,
                                            ),
                                            curve: Curves.easeOut,
                                          );
                                        }
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_fullscreen && _page.zenWord)
                  Positioned(
                    top: 8,
                    right: 64,
                    child: SafeArea(
                      child: Material(
                        shape: const CircleBorder(),
                        color: Theme.of(context).colorScheme.surface,
                        child: IconButton(
                          tooltip: 'Tamaño de palabra',
                          icon: const Icon(Icons.format_size_rounded),
                          onPressed: _adjustZenSize,
                        ),
                      ),
                    ),
                  ),
                if (_fullscreen)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: SafeArea(
                      child: Material(
                        color: Theme.of(context).colorScheme.surface
                            .withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        elevation: 2,
                        child: IconButton(
                          tooltip: 'Salir de pantalla completa',
                          icon: const Icon(Icons.fullscreen_exit_rounded),
                          onPressed: () => _setFullscreen(false),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One unbounded page: a viewport-sized paper backdrop plus a large transformed
/// ink surface.
class _InfinitePage extends StatelessWidget {
  const _InfinitePage({
    required this.page,
    required this.tool,
    required this.color,
    required this.width,
    required this.stylusOnly,
    required this.transform,
    required this.onTouchRejected,
    required this.onMultiTouch,
    required this.onStrokeActive,
    required this.onCommit,
    required this.active,
    required this.zenZoom,
  });

  final NotePage page;
  final InkTool tool;
  final Color color;
  final double width;
  final bool stylusOnly;
  final TransformationController transform;
  final VoidCallback onTouchRejected;
  final ValueChanged<bool> onMultiTouch;
  final ValueChanged<bool> onStrokeActive;
  final VoidCallback onCommit;
  final bool active;
  final double zenZoom;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final world = _EditorScreenState._worldExtent;
    final origin = _EditorScreenState._origin;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Whenever the transform is reset, centre the viewport on the ink (or
        // on the world origin for an empty page). Child = world + origin.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted || !active || !transform.value.isIdentity())
            return;
          if (page.isPractice) {
            final baseScale = ((constraints.maxWidth - 32) / practiceSize.width)
                .clamp(0.2, 1.35);
            final scale = (baseScale * (page.zenWord ? zenZoom : 1.0)).clamp(
              0.2,
              5.0,
            );
            transform.value = Matrix4.identity()
              ..translate(
                (constraints.maxWidth - practiceSize.width * scale) / 2 -
                    origin.dx * scale,
                (page.zenWord
                        ? (constraints.maxHeight -
                                  practiceSize.height * scale) /
                              2
                        : 20) -
                    origin.dy * scale,
              )
              ..scale(scale);
            return;
          }
          final bounds = inkBounds(page.strokes);
          final target = bounds?.center ?? Offset.zero;
          transform.value = Matrix4.identity()
            ..translate(
              constraints.maxWidth / 2 - target.dx - origin.dx,
              constraints.maxHeight / 2 - target.dy - origin.dy,
            );
        });

        return Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: transform,
                builder: (context, _) {
                  final matrix = transform.value;
                  final scale = matrix.getMaxScaleOnAxis();
                  final tx = matrix.getTranslation().x;
                  final ty = matrix.getTranslation().y;
                  return PaperBackground(
                    style: page.isPractice ? PaperStyle.blank : page.paper,
                    scale: scale,
                    offset: Offset(tx, ty),
                    dark: dark,
                  );
                },
              ),
            ),
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: transform,
                constrained: false,
                minScale: 0.2,
                maxScale: 5,
                boundaryMargin: const EdgeInsets.all(
                  _EditorScreenState._worldExtent,
                ),
                panEnabled: tool == InkTool.hand,
                scaleEnabled: true,
                child: SizedBox(
                  width: world,
                  height: world,
                  child: Stack(
                    children: [
                      if (page.isPractice)
                        Positioned(
                          left: origin.dx,
                          top: origin.dy,
                          child: IgnorePointer(
                            child: PracticeSheet(page: page),
                          ),
                        ),
                      InkCanvas(
                        page: page,
                        tool: tool,
                        color: color,
                        width: width,
                        origin: origin,
                        stylusOnly: stylusOnly,
                        enabled: active,
                        onTouchRejected: onTouchRejected,
                        onMultiTouch: onMultiTouch,
                        onStrokeActive: onStrokeActive,
                        onCommit: onCommit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (page.strokes.isEmpty && !page.isPractice)
              Positioned(
                left: 0,
                right: 0,
                bottom: 96,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface
                            .withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.gesture_rounded,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            stylusOnly
                                ? 'Dibuja con el lápiz'
                                : 'Dibuja con el dedo o el lápiz',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
