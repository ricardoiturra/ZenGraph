import 'package:flutter/material.dart';

import '../models.dart';
import '../widgets/ink_canvas.dart';

/// Minimal floating toolbar for the infinite canvas.
///
/// Design intent: the ink is the hero, so the chrome is a single pill that
/// collapses to a 40 px handle and slides away while a stroke is in progress.
/// Secondary actions (paper, pages, stylus-only, thickness) live behind one
/// overflow button instead of a second row.
class EditorToolbar extends StatelessWidget {
  const EditorToolbar({
    super.key,
    required this.tool,
    required this.color,
    required this.width,
    required this.palette,
    required this.stylusOnly,
    required this.expanded,
    required this.onExpand,
    required this.onCollapse,
    required this.onTool,
    required this.onColor,
    required this.onWidth,
    required this.onStylusOnly,
    required this.onAddPage,
    required this.onDeletePage,
    required this.onPaper,
    required this.onResetZoom,
    required this.pageLabel,
    required this.pageCount,
    this.zenWords = false,
    required this.onPrev,
    required this.onNext,
    required this.playing,
    required this.hasTrack,
    required this.onToggleMusic,
    required this.onNextTrack,
    required this.onOpenMusic,
    required this.onFullscreen,
  });

  final InkTool tool;
  final Color color;
  final double width;
  final List<Color> palette;
  final bool stylusOnly;
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onCollapse;
  final ValueChanged<InkTool> onTool;
  final ValueChanged<Color> onColor;
  final ValueChanged<double> onWidth;
  final ValueChanged<bool> onStylusOnly;
  final VoidCallback? onAddPage;
  final VoidCallback? onDeletePage;
  final VoidCallback onPaper;
  final VoidCallback onResetZoom;
  final String pageLabel;
  final int pageCount;
  final bool zenWords;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final bool playing;
  final bool hasTrack;
  final VoidCallback onToggleMusic;
  final VoidCallback onNextTrack;
  final VoidCallback onOpenMusic;
  final VoidCallback onFullscreen;

  static const _widthPresets = <(String, double, double)>[
    ('Fino', 1.5, 3),
    ('Normal', 3, 5),
    ('Grueso', 6, 8),
    ('Marcador', 10, 12),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface.withValues(alpha: 0.96);

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          constraints: const BoxConstraints(maxWidth: 560),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(expanded ? 22 : 20),
            border: Border.all(color: theme.colorScheme.outlineVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(
            horizontal: expanded ? 10 : 8,
            vertical: 6,
          ),
          child: expanded
              ? LayoutBuilder(
                  builder: (context, bounds) => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _expanded(
                      context,
                      showPalette: bounds.maxWidth >= 520,
                    ),
                  ),
                )
              : _collapsed(context),
        ),
      ),
    );
  }

  Widget _collapsed(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _swatch(color, size: 20, selected: true),
        const SizedBox(width: 10),
        _penEraserButton(context),
        const SizedBox(width: 4),
        _musicButton(context),
        if (hasTrack) ...[
          IconButton(
            onPressed: onNextTrack,
            tooltip: 'Siguiente',
            visualDensity: VisualDensity.compact,
            iconSize: 17,
            style: IconButton.styleFrom(
              minimumSize: const Size(28, 28),
              padding: const EdgeInsets.all(3),
            ),
            icon: const Icon(Icons.skip_next_rounded),
          ),
        ],
        if (pageCount > 1) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left_rounded),
            tooltip: zenWords ? 'Palabra anterior' : 'Página anterior',
            visualDensity: VisualDensity.compact,
          ),
          Text(
            pageLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
            tooltip: zenWords ? 'Palabra siguiente' : 'Página siguiente',
            visualDensity: VisualDensity.compact,
          ),
        ],
        const SizedBox(width: 4),
        IconButton(
          onPressed: onExpand,
          tooltip: 'Mostrar herramientas',
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          icon: const Icon(Icons.unfold_more_rounded),
        ),
      ],
    );
  }

  Widget _expanded(BuildContext context, {required bool showPalette}) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _toolButton(context, Icons.edit_rounded, 'Lápiz', InkTool.pen),
        _toolButton(
          context,
          Icons.auto_fix_normal_rounded,
          'Goma',
          InkTool.eraser,
        ),
        _toolButton(context, Icons.pan_tool_outlined, 'Mover', InkTool.hand),
        if (showPalette) ...[
          const SizedBox(width: 6),
          Container(
            width: 1,
            height: 22,
            color: theme.colorScheme.outlineVariant,
          ),
          const SizedBox(width: 8),
          for (final c in palette) ...[
            GestureDetector(
              onTap: () => onColor(c),
              child: _swatch(
                c,
                size: 20,
                selected: c.toARGB32() == color.toARGB32(),
              ),
            ),
            const SizedBox(width: 6),
          ],
        ],
        _musicButton(context),
        const SizedBox(width: 2),
        const SizedBox(width: 2),
        if (pageCount > 1) ...[
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left_rounded),
            tooltip: zenWords ? 'Palabra anterior' : 'Página anterior',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
          ),
          Text(
            pageLabel,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          IconButton(
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right_rounded),
            tooltip: zenWords ? 'Palabra siguiente' : 'Página siguiente',
            visualDensity: VisualDensity.compact,
            iconSize: 20,
          ),
        ],
        PopupMenuButton<String>(
          tooltip: 'Más',
          icon: const Icon(Icons.more_horiz_rounded, size: 20),
          onSelected: (value) {
            switch (value) {
              case 'music':
                onOpenMusic();
              case 'musicnext':
                onNextTrack();
              case 'paper':
                onPaper();
              case 'add':
                onAddPage?.call();
              case 'delete':
                onDeletePage?.call();
              case 'zoom':
                onResetZoom();
              case 'fullscreen':
                onFullscreen();
              case 'stylus':
                onStylusOnly(!stylusOnly);
              case 'thin':
                onWidth(1.5);
              case 'normal':
                onWidth(3);
              case 'thick':
                onWidth(6);
              case 'marker':
                onWidth(10);
            }
          },
          itemBuilder: (context) => [
            if (!showPalette)
              for (final (index, swatch) in palette.indexed)
                PopupMenuItem(
                  onTap: () => onColor(swatch),
                  child: Row(
                    children: [
                      _swatch(swatch, size: 19, selected: swatch == color),
                      const SizedBox(width: 12),
                      Text(
                        const [
                          'Tinta',
                          'Azul',
                          'Rosa',
                          'Verde',
                          'Naranja',
                          'Violeta',
                          'Blanco',
                        ][index],
                      ),
                    ],
                  ),
                ),
            if (!showPalette) const PopupMenuDivider(),
            PopupMenuItem(
              value: 'stylus',
              child: Row(
                children: [
                  Icon(
                    !stylusOnly
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  const Text('Escribir con el dedo'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            for (final p in _widthPresets)
              PopupMenuItem(
                value: switch (p.$1) {
                  'Fino' => 'thin',
                  'Normal' => 'normal',
                  'Grueso' => 'thick',
                  _ => 'marker',
                },
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Center(
                        child: Container(
                          width: p.$2 + 4,
                          height: p.$2 + 4,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(p.$1),
                  ],
                ),
              ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: 'paper',
              child: Text('Fondo del lienzo'),
            ),
            if (onAddPage != null)
              const PopupMenuItem(value: 'add', child: Text('Añadir página')),
            if (onDeletePage != null)
              const PopupMenuItem(
                value: 'delete',
                child: Text('Borrar página'),
              ),
            const PopupMenuItem(value: 'zoom', child: Text('Centrar lienzo')),
            const PopupMenuItem(
              value: 'fullscreen',
              child: Text('Pantalla completa'),
            ),
          ],
        ),
        IconButton(
          onPressed: onCollapse,
          tooltip: 'Ocultar herramientas',
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          icon: const Icon(Icons.unfold_less_rounded),
        ),
      ],
    );
  }

  Widget _swatch(Color c, {required double size, required bool selected}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(
          color: c == Colors.white
              ? Colors.blueGrey
              : selected
              ? Colors.white
              : Colors.transparent,
          width: selected ? 2 : (c == Colors.white ? 1 : 0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: selected ? 0.35 : 0.15),
            blurRadius: selected ? 4 : 2,
          ),
        ],
      ),
    );
  }

  /// One compact control: toggles playback, opens the library when nothing is
  /// loaded, and skips to the next track on long press.
  Widget _musicButton(BuildContext context) {
    final theme = Theme.of(context);
    final icon = !hasTrack
        ? Icons.music_note_outlined
        : (playing ? Icons.pause_rounded : Icons.play_arrow_rounded);
    return Tooltip(
      message: hasTrack
          ? (playing ? 'Pausar música' : 'Reanudar música')
          : 'Música de fondo',
      child: GestureDetector(
        onLongPress: hasTrack ? onNextTrack : null,
        child: IconButton(
          onPressed: hasTrack ? onToggleMusic : onOpenMusic,
          visualDensity: VisualDensity.compact,
          iconSize: 18,
          style: IconButton.styleFrom(
            minimumSize: const Size(30, 30),
            padding: const EdgeInsets.all(4),
            backgroundColor: hasTrack && playing
                ? theme.colorScheme.primary.withValues(alpha: 0.14)
                : Colors.transparent,
            foregroundColor: hasTrack
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
          icon: Icon(icon),
        ),
      ),
    );
  }

  Widget _penEraserButton(BuildContext context) {
    final useEraser = tool == InkTool.pen;
    return _toolButton(
      context,
      useEraser ? Icons.auto_fix_normal_rounded : Icons.edit_rounded,
      useEraser ? 'Cambiar a goma' : 'Cambiar a lápiz',
      useEraser ? InkTool.eraser : InkTool.pen,
      highlighted: tool == InkTool.pen || tool == InkTool.eraser,
    );
  }

  Widget _toolButton(
    BuildContext context,
    IconData icon,
    String tooltip,
    InkTool value, {
    bool? highlighted,
  }) {
    final theme = Theme.of(context);
    final selected = highlighted ?? tool == value;
    return IconButton(
      onPressed: () => onTool(value),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? theme.colorScheme.primary
            : Colors.transparent,
        foregroundColor: selected
            ? theme.colorScheme.onPrimary
            : theme.colorScheme.onSurfaceVariant,
        padding: const EdgeInsets.all(5),
        minimumSize: const Size(30, 30),
      ),
      icon: Icon(icon, size: 17),
    );
  }
}

/// Paper picker sheet, kept out of the toolbar.
Future<PaperStyle?> showPaperPicker(BuildContext context, PaperStyle current) {
  return showModalBottomSheet<PaperStyle>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: Row(
              children: [
                Text(
                  'Fondo del lienzo',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          for (final style in PaperStyle.values)
            ListTile(
              leading: Icon(switch (style) {
                PaperStyle.blank => Icons.blur_on_rounded,
                PaperStyle.ruled => Icons.format_align_left_rounded,
                PaperStyle.grid => Icons.grid_on_rounded,
                PaperStyle.dotted => Icons.blur_circular_rounded,
              }),
              title: Text(switch (style) {
                PaperStyle.blank => 'Liso',
                PaperStyle.ruled => 'Rayas',
                PaperStyle.grid => 'Cuadrícula',
                PaperStyle.dotted => 'Puntos',
              }),
              trailing: style == current
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => Navigator.pop(context, style),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
