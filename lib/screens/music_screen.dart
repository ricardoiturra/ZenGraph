import 'package:flutter/material.dart';

import '../models.dart';
import '../music/global.dart';
import '../music/library.dart';
import '../widgets/confirm.dart';
import '../store.dart';
import 'music_playlist_screen.dart';

/// Background sound library plus playlist management.
class MusicScreen extends StatelessWidget {
  const MusicScreen({super.key, required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Música')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createPlaylist(context),
        icon: const Icon(Icons.playlist_add_rounded),
        label: const Text('Playlist'),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: music,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
              children: [
                Text(
                  'Música',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sonidos generados en tu dispositivo. Suenan mientras escribes.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                _NowPlaying(store: store),
                const SizedBox(height: 22),
                _SectionTitle('Playlists', count: store.playlists.length),
                if (store.playlists.isEmpty)
                  _emptyPlaylists(theme)
                else
                  for (final p in store.playlists)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.queue_music_rounded,
                              color: theme.colorScheme.onPrimaryContainer,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            p.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text('${p.trackIds.length} pistas'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Reproducir',
                                icon: const Icon(Icons.play_arrow_rounded),
                                onPressed: p.trackIds.isEmpty
                                    ? null
                                    : () {
                                        final first = trackById(
                                          p.trackIds.first,
                                        );
                                        if (first != null) {
                                          music.play(
                                            first,
                                            queue: p.trackIds,
                                            playlistId: p.id,
                                          );
                                        }
                                      },
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) async {
                                  switch (v) {
                                    case 'open':
                                      _open(context, p);
                                    case 'rename':
                                      final name = await _askName(
                                        context,
                                        initial: p.name,
                                      );
                                      if (name != null &&
                                          name.trim().isNotEmpty) {
                                        store.renamePlaylist(p, name.trim());
                                      }
                                    case 'delete':
                                      final ok = await confirmDestructive(
                                        context,
                                        title: 'Eliminar playlist',
                                        message:
                                            '«${p.name}» se eliminará con sus ${p.trackIds.length} pistas. '
                                            'Las canciones siguen en la biblioteca.',
                                      );
                                      if (ok) store.deletePlaylist(p);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'open',
                                    child: Text('Abrir'),
                                  ),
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
                            ],
                          ),
                          onTap: () => _open(context, p),
                        ),
                      ),
                    ),
                const SizedBox(height: 22),
                const _SectionTitle('Biblioteca'),
                const SizedBox(height: 6),
                for (final t in kMusicLibrary)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 2,
                        ),
                        leading: Icon(
                          t.kind == MusicKind.noise
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(
                          t.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          t.subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (music.track?.id == t.id)
                              Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Icon(
                                  music.playing
                                      ? Icons.volume_up_rounded
                                      : Icons.pause_rounded,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            IconButton(
                              tooltip: 'Añadir a playlist',
                              icon: const Icon(
                                Icons.playlist_add_rounded,
                                size: 20,
                              ),
                              onPressed: () => _addToPlaylist(context, t),
                            ),
                            FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                minimumSize: Size.zero,
                              ),
                              onPressed: () => music.play(t),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Card(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Las pistas tonales (432/528 Hz, pulso 40 Hz, binaural) son experimentos de audio '
                            'relajante generados matemáticamente. No son tratamientos ni tienen evidencia '
                            'científica: úsalas como ambiente sonoro.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _emptyPlaylists(ThemeData theme) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Aún no hay playlists', style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            Text(
              'Crea una y añade ruidos o tonos para cada momento.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  void _open(BuildContext context, Playlist playlist) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MusicPlaylistScreen(store: store, playlist: playlist),
      ),
    );
  }

  Future<void> _createPlaylist(BuildContext context) async {
    final name = await _askName(context);
    if (name != null && name.trim().isNotEmpty) store.addPlaylist(name.trim());
  }

  Future<String?> _askName(BuildContext context, {String initial = ''}) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initial.isEmpty ? 'Nueva playlist' : 'Renombrar playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nombre'),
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

  Future<void> _addToPlaylist(BuildContext context, MusicTrack track) async {
    final target = await showModalBottomSheet<Playlist>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 10),
              child: Row(
                children: [
                  Text(
                    'Añadir a…',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            if (store.playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Crea primero una playlist'),
              ),
            for (final p in store.playlists)
              ListTile(
                leading: const Icon(Icons.queue_music_rounded),
                title: Text(p.name),
                subtitle: Text('${p.trackIds.length} pistas'),
                onTap: () => Navigator.pop(context, p),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (target != null) store.addTrackToPlaylist(target, track.id);
  }
}

class _NowPlaying extends StatelessWidget {
  const _NowPlaying({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = music.track;
    final has = t != null;
    final duration = music.duration;
    final position = music.position;
    final progress = duration.inMilliseconds == 0
        ? 0.0
        : (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    has && music.playing
                        ? Icons.volume_up_rounded
                        : Icons.music_note_rounded,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        has ? t.title : 'Nada sonando',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        has ? t.subtitle : 'Elige un sonido de la biblioteca',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                IconButton(
                  onPressed: has ? music.previous : null,
                  icon: const Icon(Icons.skip_previous_rounded),
                  tooltip: 'Anterior',
                ),
                IconButton.filled(
                  onPressed: has
                      ? music.toggle
                      : () => music.play(kMusicLibrary.first),
                  iconSize: 30,
                  padding: const EdgeInsets.all(12),
                  icon: Icon(
                    music.playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                  ),
                ),
                IconButton(
                  onPressed: has ? music.next : null,
                  icon: const Icon(Icons.skip_next_rounded),
                  tooltip: 'Siguiente',
                ),
                const SizedBox(width: 6),
                IconButton(
                  onPressed: has ? music.toggleLoop : null,
                  tooltip: music.looping
                      ? 'Repetir pista (activo)'
                      : 'Repetir pista',
                  isSelected: music.looping,
                  icon: const Icon(Icons.repeat_one_rounded),
                ),
                const Spacer(),
                Icon(
                  Icons.volume_down_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                SizedBox(
                  width: 96,
                  child: Slider(
                    value: music.volume,
                    onChanged: (v) {
                      music.setVolume(v);
                      store.setMusicVolume(v);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.count});

  final String text;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          text.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            letterSpacing: 1.1,
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: 8),
          Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ],
      ],
    );
  }
}
