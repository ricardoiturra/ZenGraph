/// Built-in sound library: generated locally by `tool/generate_audio.dart`.
///
/// The tonal tracks are labelled as experimental. They are relaxing tones and
/// amplitude patterns, **not** proven therapeutic frequencies: nothing here is
/// a medical claim.
library;

enum MusicKind { noise, tone }

class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.kind,
  });

  final String id;
  final String title;
  final String subtitle;
  final String asset;
  final MusicKind kind;
}

const kMusicLibrary = <MusicTrack>[
  MusicTrack(
    id: 'white_noise',
    title: 'Ruido blanco',
    subtitle: 'Espectro plano, enmascara sonidos del entorno',
    asset: 'assets/audio/white_noise.wav',
    kind: MusicKind.noise,
  ),
  MusicTrack(
    id: 'pink_noise',
    title: 'Ruido rosa',
    subtitle: 'Más energía en graves, menos fatigante',
    asset: 'assets/audio/pink_noise.wav',
    kind: MusicKind.noise,
  ),
  MusicTrack(
    id: 'brown_noise',
    title: 'Ruido marrón',
    subtitle: 'Graves profundos, tipo cascada lejana',
    asset: 'assets/audio/brown_noise.wav',
    kind: MusicKind.noise,
  ),
  MusicTrack(
    id: 'rain',
    title: 'Lluvia suave',
    subtitle: 'Ruido rosa con gotas y vaivén lento',
    asset: 'assets/audio/rain.wav',
    kind: MusicKind.noise,
  ),
  MusicTrack(
    id: 'tone_432',
    title: 'Tono 432 Hz',
    subtitle: 'Experimental · afinación alternativa relajante',
    asset: 'assets/audio/tone_432.wav',
    kind: MusicKind.tone,
  ),
  MusicTrack(
    id: 'tone_528',
    title: 'Tono 528 Hz',
    subtitle: 'Experimental · la llamada «frecuencia del amor», sin evidencia',
    asset: 'assets/audio/tone_528.wav',
    kind: MusicKind.tone,
  ),
  MusicTrack(
    id: 'gamma_40',
    title: 'Pulso 40 Hz',
    subtitle: 'Experimental · portadora 400 Hz modulada a 40 Hz',
    asset: 'assets/audio/gamma_40.wav',
    kind: MusicKind.tone,
  ),
  MusicTrack(
    id: 'binaural_alpha',
    title: 'Binaural 200/210 Hz',
    subtitle: 'Experimental · batido de 10 Hz, requiere auriculares',
    asset: 'assets/audio/binaural_alpha.wav',
    kind: MusicKind.tone,
  ),
];

MusicTrack? trackById(String id) {
  for (final t in kMusicLibrary) {
    if (t.id == id) return t;
  }
  return null;
}
