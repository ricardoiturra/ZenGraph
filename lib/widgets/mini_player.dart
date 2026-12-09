import 'package:flutter/material.dart';

import '../music/global.dart';

/// Compact background-player bar. Rendered above the navigation bar and above
/// the editor toolbar, so playback stays one tap away while writing.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    this.compact = false,
    this.showProgress = true,
    this.onOpen,
  });

  final bool compact;
  final bool showProgress;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: music,
      builder: (context, _) {
        final track = music.track;
        if (track == null) return const SizedBox.shrink();

        final duration = music.duration.inMilliseconds;
        final progress = duration == 0
            ? 0.0
            : (music.position.inMilliseconds / duration).clamp(0.0, 1.0);

        return Material(
          color: theme.colorScheme.surface,
          child: InkWell(
            onTap: onOpen,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                14,
                compact ? 6 : 10,
                8,
                compact ? 6 : 10,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showProgress)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 3,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        music.playing
                            ? Icons.graphic_eq_rounded
                            : Icons.pause_circle_outline_rounded,
                        size: 20,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              compact
                                  ? (_playingLabel())
                                  : '${_playingLabel()} · ${track.subtitle}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: music.previous,
                        icon: const Icon(Icons.skip_previous_rounded),
                        tooltip: 'Anterior',
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton.filled(
                        onPressed: music.toggle,
                        icon: Icon(
                          music.playing
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          size: 20,
                        ),
                        tooltip: music.playing ? 'Pausar' : 'Reproducir',
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        onPressed: music.next,
                        icon: const Icon(Icons.skip_next_rounded),
                        tooltip: 'Siguiente',
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        onPressed: music.stop,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        tooltip: 'Detener',
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _playingLabel() => music.playing ? 'Sonando de fondo' : 'En pausa';
}
