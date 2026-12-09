import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../models.dart';
import '../store.dart';
import '../widgets/confirm.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({super.key, required this.store});

  final AppStore store;

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _recording = false;
  bool _busy = false;
  String? _playingId;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _player.playerStateStream.listen((state) {
      if (!state.playing &&
          state.processingState == ProcessingState.completed) {
        setState(() => _playingId = null);
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_recording) {
        await _stopRecording();
      } else {
        await _startRecording();
      }
    } catch (e) {
      _toast('No se pudo grabar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startRecording() async {
    if (!await _recorder.hasPermission()) {
      _toast('Permiso de micrófono denegado');
      return;
    }
    var path = 'zengraph-${DateTime.now().millisecondsSinceEpoch}.m4a';
    if (!kIsWeb) {
      final dir = await getApplicationDocumentsDirectory();
      path = '${dir.path}/$path';
    }
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );
    setState(() {
      _recording = true;
      _elapsed = Duration.zero;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _recording) {
        setState(() => _elapsed += const Duration(seconds: 1));
      }
    });
  }

  Future<void> _stopRecording() async {
    _ticker?.cancel();
    final path = await _recorder.stop();
    setState(() => _recording = false);
    if (path == null) return;
    final count = widget.store.recordings.length + 1;
    widget.store.addRecording(
      Recording(
        id: widget.store.newId(),
        name: 'Audio ${count.toString().padLeft(3, '0')}',
        path: path,
        durationMs: _elapsed.inMilliseconds,
        createdAt: DateTime.now(),
      ),
    );
    setState(() => _elapsed = Duration.zero);
    _toast('Grabación guardada');
  }

  Future<void> _togglePlay(Recording r) async {
    try {
      if (_playingId == r.id) {
        await _player.pause();
        setState(() => _playingId = null);
        return;
      }
      await _player.stop();
      if (kIsWeb) {
        await _player.setUrl(r.path);
      } else {
        await _player.setFilePath(r.path);
      }
      _player.play();
      setState(() => _playingId = r.id);
    } catch (e) {
      _toast('No se pudo reproducir: $e');
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  static String _fmt(int ms) {
    final d = Duration(milliseconds: ms);
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recordings = widget.store.recordings;
    return Scaffold(
      appBar: AppBar(title: const Text('Audio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(
            child: Column(
              children: [
                const SizedBox(height: 8),
                Text(
                  _recording ? _fmt(_elapsed.inMilliseconds) : 'Notas de voz',
                  style: _recording
                      ? theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                      : theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                ),
                const SizedBox(height: 6),
                Text(
                  _recording
                      ? 'Grabando… toca para detener'
                      : 'Se guardan en este dispositivo',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _toggleRecording,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: _recording ? 96 : 84,
                    height: _recording ? 96 : 84,
                    decoration: BoxDecoration(
                      color: _recording
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (_recording
                                      ? theme.colorScheme.error
                                      : theme.colorScheme.primary)
                                  .withValues(alpha: 0.35),
                          blurRadius: 24,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      _recording ? Icons.stop_rounded : Icons.mic_rounded,
                      color: theme.colorScheme.onPrimary,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
              ],
            ),
          ),
          if (recordings.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    size: 44,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(height: 10),
                  Text('Sin grabaciones', style: theme.textTheme.titleSmall),
                ],
              ),
            )
          else
            for (final r in recordings)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    leading: IconButton.filledTonal(
                      onPressed: () => _togglePlay(r),
                      icon: Icon(
                        _playingId == r.id
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    title: Text(
                      r.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${_fmt(r.durationMs)} · ${r.createdAt.day}/${r.createdAt.month}',
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'rename') {
                          final name = await _askName(context, r.name);
                          if (name != null && name.trim().isNotEmpty) {
                            widget.store.renameRecording(r, name.trim());
                          }
                        } else if (v == 'delete') {
                          final ok = await confirmDestructive(
                            context,
                            title: 'Eliminar grabación',
                            message:
                                '«${r.name}» se borrará del dispositivo. No se puede deshacer.',
                          );
                          if (ok) widget.store.deleteRecording(r.id);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'rename',
                          child: Text('Renombrar'),
                        ),
                        PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Future<String?> _askName(BuildContext context, String initial) {
    final controller = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renombrar grabación'),
        content: TextField(controller: controller, autofocus: true),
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
