import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'library.dart';

/// Background playback for the sound library and playlists.
///
/// A single [AudioPlayer] instance keeps playing while the user navigates or
/// writes, and survives screen changes because the service lives above them.
class MusicService extends ChangeNotifier {
  MusicService() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed &&
          _player.loopMode == LoopMode.off) {
        next();
      }
      notifyListeners();
    });
    _player.positionStream.listen((_) => notifyListeners());
    _player.durationStream.listen((_) => notifyListeners());
  }

  final AudioPlayer _player = AudioPlayer();

  String? _trackId;
  List<String> _queue = const [];
  int _queueIndex = -1;
  String? _playlistId;
  bool _busy = false;

  MusicTrack? get track => _trackId == null ? null : trackById(_trackId!);
  String? get playlistId => _playlistId;
  bool get playing => _player.playing;
  bool get looping => _player.loopMode != LoopMode.off;
  Duration get position => _player.position;
  Duration get duration => _player.duration ?? Duration.zero;
  double get volume => _player.volume;
  bool get hasTrack => _trackId != null;

  Future<void> play(
    MusicTrack track, {
    List<String>? queue,
    String? playlistId,
  }) async {
    if (_busy) return;
    _busy = true;
    try {
      if (queue != null && queue.isNotEmpty) {
        _queue = queue;
        _queueIndex = queue.indexOf(track.id).clamp(0, queue.length - 1);
      } else {
        _queue = [track.id];
        _queueIndex = 0;
      }
      _playlistId = playlistId;
      _trackId = track.id;
      notifyListeners();
      await _player.setAsset(track.asset);
      await _player.setLoopMode(LoopMode.one);
      _player.play().catchError((Object error) {
        debugPrint('music: playback error: $error');
      });
    } on PlayerException catch (e) {
      debugPrint('music: cannot play ${track.id}: ${e.message}');
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> toggle() async {
    if (!hasTrack) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      await _player.play();
    }
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    _trackId = null;
    _playlistId = null;
    notifyListeners();
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    _queueIndex = (_queueIndex + 1) % _queue.length;
    final id = _queue[_queueIndex];
    final t = trackById(id);
    if (t != null) await play(t, queue: _queue, playlistId: _playlistId);
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    _queueIndex = (_queueIndex - 1 + _queue.length) % _queue.length;
    final id = _queue[_queueIndex];
    final t = trackById(id);
    if (t != null) await play(t, queue: _queue, playlistId: _playlistId);
  }

  Future<void> setVolume(double value) async {
    await _player.setVolume(value.clamp(0, 1));
    notifyListeners();
  }

  /// Toggle between looping the current track and advancing through the queue.
  Future<void> toggleLoop() async {
    await _player.setLoopMode(looping ? LoopMode.off : LoopMode.one);
    notifyListeners();
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
