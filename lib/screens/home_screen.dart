import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../widgets/ink_canvas.dart';
import '../widgets/confirm.dart';
import '../widgets/note_dialogs.dart';
import 'editor_screen.dart';
import 'templates_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.onOpenAudio,
    required this.onOpenFolders,
  });

  final AppStore store;
  final VoidCallback onOpenAudio;
  final VoidCallback onOpenFolders;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  bool _searching = false;
  bool _onlyFavorites = false;
  String? _folderId;
  String? _tag;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final notes = store.notesIn(
      _folderId,
      onlyFavorites: _onlyFavorites,
      query: _search.text,
    );
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nueva'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ZenGraph',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${store.notes.length} notas · todo en tu dispositivo',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Carpetas',
                      icon: const Icon(Icons.folder_outlined),
                      onPressed: widget.onOpenFolders,
                    ),
                    IconButton.filled(
                      onPressed: () {
                        setState(() => _searching = !_searching);
                        if (!_searching) _search.clear();
                      },
                      icon: Icon(
                        _searching ? Icons.close_rounded : Icons.search_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () =>
                          setState(() => store.setGridView(!store.gridView)),
                      icon: Icon(
                        store.gridView
                            ? Icons.view_list_rounded
                            : Icons.grid_view_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_searching)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: TextField(
                    controller: _search,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Buscar en títulos y texto…',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  children: [
                    _chip('Todas', !_onlyFavorites && _folderId == null, () {
                      setState(() {
                        _onlyFavorites = false;
                        _folderId = null;
                      });
                    }),
                    _chip('Favoritas', _onlyFavorites, () {
                      setState(() {
                        _onlyFavorites = !_onlyFavorites;
                        _folderId = null;
                      });
                    }),
                    for (final f in store.folders)
                      _chip(f.name, _folderId == f.id, () {
                        setState(
                          () => _folderId = _folderId == f.id ? null : f.id,
                        );
                      }),
                  ],
                ),
              ),
            ),
            if (store.allTags.isNotEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8, top: 6),
                        child: Icon(
                          Icons.sell_outlined,
                          size: 16,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      for (final t in store.allTags)
                        _chip(t, _tag?.toLowerCase() == t.toLowerCase(), () {
                          setState(() {
                            _tag = _tag?.toLowerCase() == t.toLowerCase()
                                ? null
                                : t;
                          });
                        }),
                    ],
                  ),
                ),
              ),
            if (notes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _EmptyState(
                  searching:
                      _search.text.isNotEmpty ||
                      _onlyFavorites ||
                      _folderId != null,
                  onCreate: _showCreateSheet,
                ),
              )
            else
              store.gridView
                  ? SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 260,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 0.78,
                            ),
                        delegate: SliverChildBuilderDelegate(
                          (context, i) => NoteCard(
                            note: notes[i],
                            folderName: _folderName(notes[i].folderId),
                            onTap: () => _open(notes[i]),
                            onLongPress: () => _showNoteMenu(notes[i]),
                          ),
                          childCount: notes.length,
                        ),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      sliver: SliverList.separated(
                        itemCount: notes.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => NoteRow(
                          note: notes[i],
                          folderName: _folderName(notes[i].folderId),
                          onTap: () => _open(notes[i]),
                          onLongPress: () => _showNoteMenu(notes[i]),
                        ),
                      ),
                    ),
          ],
        ),
      ),
    );
  }

  String? _folderName(String? id) {
    if (id == null) return null;
    for (final f in widget.store.folders) {
      if (f.id == id) return f.name;
    }
    return null;
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
    ),
  );

  void _open(Note note) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditorScreen(store: widget.store, note: note),
      ),
    );
  }

  void _showCreateSheet() {
    final store = widget.store;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: Row(
                children: [
                  Text(
                    'Crear',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            _CreateTile(
              icon: Icons.note_add_outlined,
              title: 'Página en blanco',
              subtitle: 'Un lienzo limpio para dibujar',
              onTap: () {
                Navigator.pop(context);
                final n = store.createNote();
                _open(n);
              },
            ),
            _CreateTile(
              icon: Icons.draw_outlined,
              title: 'Escritura a mano',
              subtitle: 'Lienzo con puntos, listo para el lápiz',
              onTap: () {
                Navigator.pop(context);
                final n = store.createNote(
                  title: 'Escritura a mano',
                  paper: PaperStyle.dotted,
                );
                _open(n);
              },
            ),
            _CreateTile(
              icon: Icons.mic_none_rounded,
              title: 'Grabar audio',
              subtitle: 'Notas de voz guardadas localmente',
              onTap: () {
                Navigator.pop(context);
                widget.onOpenAudio();
              },
            ),
            _CreateTile(
              icon: Icons.dashboard_customize_outlined,
              title: 'Desde plantilla',
              subtitle: 'Reunión, clase, diario, ideas…',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        TemplatesScreen(store: store, selectMode: true),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showNoteMenu(Note note) {
    final store = widget.store;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.drive_file_rename_outline_rounded),
              title: const Text('Renombrar'),
              onTap: () async {
                Navigator.pop(context);
                final title = await showRenameNoteDialog(context, note.title);
                if (title != null) store.renameNote(note, title);
              },
            ),
            ListTile(
              leading: const Icon(Icons.sell_outlined),
              title: const Text('Categorías'),
              subtitle: Text(
                note.tags.isEmpty ? 'Sin categorías' : note.tags.join(' · '),
              ),
              onTap: () async {
                Navigator.pop(context);
                final tags = await showTagsDialog(
                  context,
                  initial: note.tags,
                  suggestions: store.allTags,
                );
                if (tags != null) store.setTags(note, tags);
              },
            ),
            ListTile(
              leading: Icon(
                note.favorite ? Icons.star_rounded : Icons.star_outline_rounded,
              ),
              title: Text(
                note.favorite ? 'Quitar de favoritas' : 'Marcar como favorita',
              ),
              onTap: () {
                store.toggleFavorite(note);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.drive_file_move_outline),
              title: const Text('Mover a carpeta'),
              onTap: () {
                Navigator.pop(context);
                _pickFolder(note);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: const Text('Duplicar'),
              onTap: () {
                store.duplicateNote(note);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Eliminar'),
              onTap: () async {
                Navigator.pop(context);
                final ok = await confirmDestructive(
                  context,
                  title: 'Eliminar nota',
                  message: note.title.isEmpty
                      ? 'Se borrarán las páginas y los trazos de esta nota. No se puede deshacer.'
                      : '«${note.title}» y todos sus trazos se borrarán. No se puede deshacer.',
                );
                if (ok) store.deleteNote(note.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFolder(Note note) async {
    final store = widget.store;
    final choice = await showFolderPickerDialog(
      context,
      folders: store.folders,
      currentId: note.folderId,
    );
    if (choice == null) return;
    store.moveToFolder(note, choice == kNoFolder ? null : choice);
  }
}

String friendlyDate(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) {
    return 'Hoy ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }
  if (diff == 1) return 'Ayer';
  if (diff < 7) return 'Hace $diff días';
  const months = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  return '${d.day} ${months[d.month - 1]}';
}

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onLongPress,
    this.folderName,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final String? folderName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 5, child: InkThumbnail(page: note.pages.first)),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title.isEmpty ? 'Sin título' : note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (note.favorite)
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFF2B300),
                          ),
                      ],
                    ),
                    if (note.tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          note.tags.map((t) => '#$t').join('  '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: Text(
                        note.snippet,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            friendlyDate(note.updatedAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (folderName != null) ...[
                          Icon(
                            Icons.folder_rounded,
                            size: 12,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(width: 3),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 96),
                            child: Text(
                              folderName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                          ),
                        ] else if (note.pages.length > 1) ...[
                          Icon(
                            Icons.layers_outlined,
                            size: 13,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${note.pages.length}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NoteRow extends StatelessWidget {
  const NoteRow({
    super.key,
    required this.note,
    required this.onTap,
    required this.onLongPress,
    this.folderName,
  });

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final String? folderName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: InkThumbnail(page: note.pages.first),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title.isEmpty ? 'Sin título' : note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (note.favorite)
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: Color(0xFFF2B300),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      note.snippet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      friendlyDate(note.updatedAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateTile extends StatelessWidget {
  const _CreateTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Icon(
          icon,
          color: theme.colorScheme.onPrimaryContainer,
          size: 20,
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.searching, required this.onCreate});

  final bool searching;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.6,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                searching ? Icons.search_off_rounded : Icons.edit_note_rounded,
                size: 44,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              searching ? 'Sin resultados' : 'Tu primera nota',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searching ? 'Prueba con otra palabra o quita los filtros.' : 'Crea una nota, dibuja a mano o graba una idea.\nTodo se guarda en tu dispositivo.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Crear nota'),
            ),
          ],
        ),
      ),
    );
  }
}
