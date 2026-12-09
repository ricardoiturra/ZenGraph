import 'package:flutter/material.dart';

import '../store.dart';
import '../widgets/confirm.dart';
import 'editor_screen.dart';
import 'home_screen.dart';

class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Carpetas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('Carpeta'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
          children: [
            const SizedBox(height: 4),
            Text(
              'Organiza tus notas por proyecto, asignatura o momento.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            if (store.folders.isEmpty)
              _empty(theme)
            else
              for (final f in store.folders)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: Color(f.color).withValues(alpha: 0.18),
                        child: Icon(
                          Icons.folder_rounded,
                          color: Color(f.color),
                        ),
                      ),
                      title: Text(
                        f.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('${store.notesIn(f.id).length} notas'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) async {
                          if (v == 'rename') {
                            final name = await _askName(
                              context,
                              initial: f.name,
                            );
                            if (name != null && name.trim().isNotEmpty) {
                              store.renameFolder(f, name.trim());
                            }
                          } else if (v == 'delete') {
                            final count = store.notesIn(f.id).length;
                            final ok = await confirmDestructive(
                              context,
                              title: 'Eliminar carpeta',
                              message: count == 0
                                  ? '«${f.name}» se eliminará. Las notas no se tocan.'
                                  : '«${f.name}» se eliminará y sus $count notas quedarán sin carpeta. '
                                        'Las notas no se borran.',
                            );
                            if (ok) store.deleteFolder(f);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'rename',
                            child: Text('Renombrar'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Eliminar'),
                          ),
                        ],
                      ),
                      onTap: () => _openNotes(context, f.id),
                    ),
                  ),
                ),
            const SizedBox(height: 8),
            Card(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.4,
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Las carpetas y notas se guardan solo en este dispositivo.',
                        style: TextStyle(fontSize: 12.5),
                      ),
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

  Widget _empty(ThemeData theme) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        Icon(
          Icons.folder_open_rounded,
          size: 48,
          color: theme.colorScheme.outline,
        ),
        const SizedBox(height: 12),
        Text('Sin carpetas todavía', style: theme.textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(
          'Crea una para agrupar notas relacionadas.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );

  void _openNotes(BuildContext context, String folderId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FolderNotesScreen(store: store, folderId: folderId),
      ),
    );
  }

  Future<void> _create(BuildContext context) async {
    final name = await _askName(context);
    if (name != null && name.trim().isNotEmpty) store.addFolder(name.trim());
  }

  Future<String?> _askName(BuildContext context, {String initial = ''}) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initial.isEmpty ? 'Nueva carpeta' : 'Renombrar carpeta'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nombre'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

class _FolderNotesScreen extends StatelessWidget {
  const _FolderNotesScreen({required this.store, required this.folderId});

  final AppStore store;
  final String folderId;

  @override
  Widget build(BuildContext context) {
    final notes = store.notesIn(folderId);
    final folder = store.folders.firstWhere((f) => f.id == folderId);
    return Scaffold(
      appBar: AppBar(title: Text(folder.name)),
      body: notes.isEmpty
          ? const Center(child: Text('Esta carpeta está vacía'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: notes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => NoteRow(
                note: notes[i],
                folderName: folder.name,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditorScreen(store: store, note: notes[i]),
                  ),
                ),
                onLongPress: () {},
              ),
            ),
    );
  }
}
