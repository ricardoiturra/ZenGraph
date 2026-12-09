import 'package:flutter/material.dart';

import '../models.dart';

/// Rename a note. Returns null when cancelled.
Future<String?> showRenameNoteDialog(BuildContext context, String initial) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Renombrar nota'),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Nombre de la nota'),
        onSubmitted: (value) => Navigator.pop(context, value),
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

/// Edit a note's categories. Returns null when cancelled.
Future<List<String>?> showTagsDialog(
  BuildContext context, {
  required List<String> initial,
  required List<String> suggestions,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (context) =>
        _TagsDialog(initial: initial, suggestions: suggestions),
  );
}

class _TagsDialog extends StatefulWidget {
  const _TagsDialog({required this.initial, required this.suggestions});

  final List<String> initial;
  final List<String> suggestions;

  @override
  State<_TagsDialog> createState() => _TagsDialogState();
}

class _TagsDialogState extends State<_TagsDialog> {
  late final List<String> _tags = [...widget.initial];
  final TextEditingController _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return;
    if (_tags.any((t) => t.toLowerCase() == value.toLowerCase())) {
      _input.clear();
      return;
    }
    setState(() => _tags.add(value));
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unused = widget.suggestions
        .where((s) => !_tags.any((t) => t.toLowerCase() == s.toLowerCase()))
        .toList();
    return AlertDialog(
      title: const Text('Categorías'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Sirven para cruzar notas entre carpetas: «Examen», «Teoría», «Práctica»…',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            if (_tags.isEmpty)
              Text('Sin categorías', style: theme.textTheme.bodySmall)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final t in _tags)
                    InputChip(
                      label: Text(t),
                      onDeleted: () => setState(() => _tags.remove(t)),
                    ),
                ],
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: _add,
                    decoration: const InputDecoration(
                      hintText: 'Nueva categoría',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _add(_input.text),
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            if (unused.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Ya usadas', style: theme.textTheme.labelSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in unused)
                    ActionChip(label: Text(s), onPressed: () => _add(s)),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _tags),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

const String kNoFolder = '__none__';

/// Pick a folder (used as subject/topic). Returns null when cancelled,
/// [kNoFolder] to remove the note from any folder, or the folder id.
Future<String?> showFolderPickerDialog(
  BuildContext context, {
  required List<NoteFolder> folders,
  String? currentId,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Carpeta / materia'),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, kNoFolder),
          child: Row(
            children: [
              Icon(
                currentId == null
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                size: 18,
              ),
              const SizedBox(width: 10),
              const Text('Sin carpeta'),
            ],
          ),
        ),
        for (final f in folders)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, f.id),
            child: Row(
              children: [
                Icon(
                  currentId == f.id
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(f.name)),
              ],
            ),
          ),
        if (folders.isEmpty)
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: Text('Crea carpetas en la pestaña Carpetas'),
          ),
        const SizedBox(height: 6),
      ],
    ),
  );
}
