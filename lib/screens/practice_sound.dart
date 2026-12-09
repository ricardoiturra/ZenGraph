import 'package:flutter/material.dart';

import '../music/global.dart';
import '../music/library.dart';
import '../store.dart';
import '../widgets/mini_player.dart';
import 'music_screen.dart';

Future<void> openPracticeSound(BuildContext context, AppStore store) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: AnimatedBuilder(
        animation: music,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Música de fondo',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.queue_music_rounded),
                    tooltip: 'Playlists',
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MusicScreen(store: store),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const MiniPlayer(compact: false, showProgress: true),
            Slider(
              value: store.musicVolume,
              label: 'Volumen',
              onChanged: (value) {
                store.setMusicVolume(value);
                music.setVolume(value);
              },
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    leading: const Icon(Icons.volume_off_outlined),
                    title: const Text('Silencio'),
                    onTap: () {
                      store.rememberPracticeSound(null);
                      music.stop();
                    },
                  ),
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
                      trailing: Icon(
                        music.track?.id == t.id && music.playing
                            ? Icons.volume_up_rounded
                            : Icons.play_arrow_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      onTap: () {
                        store.rememberPracticeSound(t.id);
                        music.play(t);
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
