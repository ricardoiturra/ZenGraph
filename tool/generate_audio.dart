// Generates the built-in sound library for Kaligraph.
//
// Everything is synthesised locally with plain Dart: no third-party samples,
// no licences and no network. Output is 16-bit PCM WAV, loop-friendly
// (integer number of cycles for tones, seamless noise for noise beds).
//
// Usage: dart run tool/generate_audio.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const int sampleRate = 22050;
const int seconds = 8;

void main() {
  final dir = Directory('assets/audio');
  dir.createSync(recursive: true);

  final rnd = Random(20261209);

  // Noise beds (mono).
  _write('white_noise', _whiteNoise(rnd), sampleRate, 1);
  _write('pink_noise', _pinkNoise(rnd), sampleRate, 1);
  _write('brown_noise', _brownNoise(rnd), sampleRate, 1);
  _write('rain', _rain(rnd), sampleRate, 1);

  // Tonal / pseudo-frequency tracks. Integer cycle counts keep the loop click-free.
  _write('tone_528', _sine(528, 0.28), sampleRate, 1);
  _write('tone_432', _sine(432, 0.28), sampleRate, 1);
  _write('gamma_40', _amplitudeModulated(400, 40, 0.22), sampleRate, 1);
  _write('binaural_alpha', _binaural(200, 210, 0.22), sampleRate, 2);

  stdout.writeln('Generated ${dir.listSync().length} files in ${dir.path}');
}

// ------------------------------------------------------------------ helpers
double _fade(double t, int n) {
  const fade = 0.01; // seconds of fade at both ends of the loop
  final edge = (fade * sampleRate).toInt();
  if (t < edge) return t / edge;
  if (t > n - edge) return (n - t) / edge;
  return 1;
}

void _write(String name, List<double> samples, int rate, int channels) {
  final frameCount = samples.length ~/ channels;
  final bytes = ByteData(44 + frameCount * channels * 2);
  void ascii(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      bytes.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  final dataBytes = frameCount * channels * 2;
  ascii(0, 'RIFF');
  bytes.setUint32(4, 36 + dataBytes, Endian.little);
  ascii(8, 'WAVE');
  ascii(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, channels, Endian.little);
  bytes.setUint32(24, rate, Endian.little);
  bytes.setUint32(28, rate * channels * 2, Endian.little);
  bytes.setUint16(32, channels * 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  ascii(36, 'data');
  bytes.setUint32(40, dataBytes, Endian.little);

  for (var i = 0; i < samples.length; i++) {
    final v = samples[i].clamp(-1.0, 1.0);
    bytes.setInt16(44 + i * 2, (v * 32767).round(), Endian.little);
  }
  File('assets/audio/$name.wav').writeAsBytesSync(bytes.buffer.asUint8List());
  stdout.writeln(
    '  $name.wav  ${(44 + dataBytes) ~/ 1024} KiB  ${channels == 2 ? 'stereo' : 'mono'}',
  );
}

double _gauss(Random r) {
  // Box–Muller without log(0).
  final u1 = max(r.nextDouble(), 1e-9);
  final u2 = r.nextDouble();
  return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
}

// -------------------------------------------------------------- noise beds
List<double> _whiteNoise(Random r) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    out[i] = _gauss(r) * 0.22 * _fade(i.toDouble(), n);
  }
  return out;
}

/// Paul Kellet's pink filter: −3 dB/octave, pleasant for masking.
List<double> _pinkNoise(Random r) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n, 0);
  var b0 = 0.0, b1 = 0.0, b2 = 0.0, b3 = 0.0, b4 = 0.0, b5 = 0.0, b6 = 0.0;
  for (var i = 0; i < n; i++) {
    final w = _gauss(r);
    b0 = 0.99886 * b0 + w * 0.0555179;
    b1 = 0.99332 * b1 + w * 0.0750759;
    b2 = 0.96900 * b2 + w * 0.1538520;
    b3 = 0.86650 * b3 + w * 0.3104856;
    b4 = 0.55000 * b4 + w * 0.5329522;
    b5 = -0.7616 * b5 - w * 0.0168980;
    final pink = b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362;
    b6 = w * 0.115926;
    out[i] = pink * 0.055 * _fade(i.toDouble(), n);
  }
  return out;
}

/// Brown/red noise: integrated white with a leak, deep and warm.
List<double> _brownNoise(Random r) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n, 0);
  var last = 0.0;
  for (var i = 0; i < n; i++) {
    final w = _gauss(r);
    last = (last + 0.02 * w) / 1.02;
    out[i] = last * 3.2 * _fade(i.toDouble(), n);
  }
  return out;
}

/// Soft rain: pink bed, slow amplitude drift and sparse droplet transients.
List<double> _rain(Random r) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n, 0);
  var b0 = 0.0, b1 = 0.0, b2 = 0.0;
  for (var i = 0; i < n; i++) {
    final w = _gauss(r);
    b0 = 0.997 * b0 + w * 0.06;
    b1 = 0.985 * b1 + w * 0.12;
    b2 = 0.900 * b2 + w * 0.24;
    final t = i / sampleRate;
    final drift = 0.75 + 0.25 * sin(2 * pi * t / seconds * 2);
    out[i] = (b0 + b1 + b2) * 0.10 * drift;
  }
  // Droplets: short decaying bursts, wrapped so the loop stays seamless.
  for (var d = 0; d < 46; d++) {
    final start = r.nextInt(n);
    final len = (0.02 * sampleRate * (0.5 + r.nextDouble())).toInt();
    final amp = 0.05 + r.nextDouble() * 0.09;
    for (var k = 0; k < len; k++) {
      final env = exp(-6 * k / len);
      out[(start + k) % n] += _gauss(r) * amp * env;
    }
  }
  for (var i = 0; i < n; i++) {
    out[i] *= _fade(i.toDouble(), n);
  }
  return out;
}

// ------------------------------------------------------------------- tones
List<double> _sine(double freq, double amp) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    out[i] = sin(2 * pi * freq * i / sampleRate) * amp;
  }
  return out;
}

/// Carrier amplitude-modulated at [beat] Hz (e.g. 40 Hz "gamma" style pulse).
List<double> _amplitudeModulated(double carrier, double beat, double amp) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n, 0);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    final env = 0.55 + 0.45 * sin(2 * pi * beat * t);
    out[i] = sin(2 * pi * carrier * t) * env * amp;
  }
  return out;
}

/// Two slightly detuned carriers, one per ear: the beat is 10 Hz (alpha claim).
List<double> _binaural(double leftHz, double rightHz, double amp) {
  final n = sampleRate * seconds;
  final out = List<double>.filled(n * 2, 0);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    out[i * 2] = sin(2 * pi * leftHz * t) * amp;
    out[i * 2 + 1] = sin(2 * pi * rightHz * t) * amp;
  }
  return out;
}
