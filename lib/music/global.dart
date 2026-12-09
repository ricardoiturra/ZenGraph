import 'music_service.dart';

/// App-wide playback service. It lives for the whole process, so playback
/// continues across screens (and while the user writes).
final MusicService music = MusicService();
