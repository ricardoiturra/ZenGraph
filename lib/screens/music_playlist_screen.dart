import 'package:flutter/material.dart';

import '../models.dart';
import '../music/global.dart';
import '../music/library.dart';
import '../store.dart';
import '../widgets/confirm.dart';
import '../widgets/mini_player.dart';

class MusicPlaylistScreen extends StatelessWidget {
  const MusicPlaylistScreen({
    super.key,
    required this.store,
    required this.playlist,
  });

  final AppStore store;
  final Playlist playlist;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
        actions: [
          IconButton(
            tooltip: 'Añadir pista',
            icon: const Icon(Icons.library_music_outlined),
            onPressed: () => _addTrack(context),
          ),
          IconButton(
            tooltip: 'Reproducir playlist',
            icon: const Icon(Icons.play_circle_outline_rounded),
            onPressed: playlist.trackIds.isEmpty
                ? null
                : () {
                    final first = trackById(playlist.trackIds.first);
                    if (first != null) {
                      music.play(
                        first,
                        queue: playlist.trackIds,
                        playlistId: playlist.id,
                      );
                    }
                  },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: music,
        builder: (context, _) {
          final tracks = playlist.trackIds
              .map(trackById)
              .whereType<MusicTrack>()
              .toList();
          return Column(
            children: [
              Expanded(
                child: tracks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.queue_music_rounded,
                                size: 44,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Playlist vacía',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Añade ruidos o tonos desde la biblioteca.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ReorderableListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: tracks.length,
                        onReorder: (from, to) {
                          final target = to > from ? to - 1 : to;
                          store.moveTrackInPlaylist(playlist, from, target);
                        },
                        itemBuilder: (context, i) {
                          final t = tracks[i];
                          final active = music.track?.id == t.id;
                          return Padding(
                            key: ValueKey('${t.id}-$i'),
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 2,
                                ),
                                leading: ReorderableDragStartListener(
                                  index: i,
                                  child: const Padding(
                                    padding: EdgeInsets.all(6),
                                    child: Icon(Icons.drag_indicator_rounded),
                                  ),
                                ),
                                title: Text(
                                  t.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? theme.colorScheme.primary
                                        : null,
                                  ),
                                ),
                                subtitle: Text(
                                  t.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Quitar',
                                      icon: const Icon(
                                        Icons.remove_circle_outline_rounded,
                                        size: 20,
                                      ),
                                      onPressed: () async {
                                        final ok = await confirmDestructive(
                                          context,
                                          title: 'Quitar de la playlist',
                                          message:
                                              '«${t.title}» dejará de sonar en «${playlist.name}». Seguirá en la biblioteca.',
                                          confirmLabel: 'Quitar',
                                        );
                                        if (ok) {
                                          store.removeTrackFromPlaylist(
                                            playlist,
                                            t.id,
                                          );
                                        }
                                      },
                                    ),
                                    IconButton.filled(
                                      tooltip: 'Reproducir',
                                      icon: Icon(
                                        active && music.playing
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        if (active) {
                                          music.toggle();
                                        } else {
                                          music.play(
                                            t,
                                            queue: playlist.trackIds,
                                            playlistId: playlist.id,
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const MiniPlayer(compact: false, showProgress: true),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addTrack(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 4, 24, 10),
                child: Row(
                  children: [
                    Text(
                      'Biblioteca',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final t in kMusicLibrary)
                      ListTile(
                        leading: Icon(
                          t.kind == MusicKind.noise
                              ? Icons.graphic_eq_rounded
                              : Icons.music_note_rounded,
                        ),
                        title: Text(t.title),
                        subtitle: Text(
                          t.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        enabled: !playlist.trackIds.contains(t.id),
                        trailing: playlist.trackIds.contains(t.id)
                            ? const Icon(Icons.check_rounded)
                            : const Icon(Icons.add_rounded),
                        onTap: () {
                          store.addTrackToPlaylist(playlist, t.id);
                          Navigator.pop(context);
                        },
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
