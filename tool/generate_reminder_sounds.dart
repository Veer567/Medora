// Generates 3 tiny original 16-bit PCM mono WAV reminder sounds (no third-party
// licence): medirem_chime.wav, medirem_bell.wav, medirem_soft.wav.
// Run once with: dart run tool/generate_reminder_sounds.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const int _sampleRate = 22050;

void main() {
  final List<({String name, List<int> pcm})> sounds =
      <({String name, List<int> pcm})>[
        (name: 'medirem_chime', pcm: _generateChime()),
        (name: 'medirem_bell', pcm: _generateBell()),
        (name: 'medirem_soft', pcm: _generateSoft()),
      ];

  final List<String> dirs = <String>[
    'android/app/src/main/res/raw',
    'ios/Runner',
  ];

  for (final String dir in dirs) {
    Directory(dir).createSync(recursive: true);
    for (final s in sounds) {
      final Uint8List wav = _encodeWav(s.pcm);
      File('$dir/${s.name}.wav').writeAsBytesSync(wav);
      stdout.writeln('Wrote $dir/${s.name}.wav (${wav.length} bytes)');
    }
  }
}

/// Two-note gentle ascending chime (C5 -> G5), 420 ms.
List<int> _generateChime() {
  const int samples = (_sampleRate * 0.42) ~/ 1;
  final List<int> out = List<int>.filled(samples, 0);
  for (int i = 0; i < samples; i++) {
    final double t = i / _sampleRate;
    final double s1 = _tone(t, 523.25, 0.0, 0.25) * 0.6;
    final double s2 = _tone(t, 783.99, 0.12, 0.30) * 0.7;
    out[i] = ((s1 + s2) * 14000).round().clamp(-32767, 32767);
  }
  return out;
}

/// Warm bell tone with soft overtone (A5 + 2*A5), 380 ms.
List<int> _generateBell() {
  const int samples = (_sampleRate * 0.38) ~/ 1;
  final List<int> out = List<int>.filled(samples, 0);
  for (int i = 0; i < samples; i++) {
    final double t = i / _sampleRate;
    final double env = math.exp(-t * 9.0) * math.min(1.0, t / 0.008);
    final double wave =
        0.75 * math.sin(2 * math.pi * 880.0 * t) +
        0.25 * math.sin(2 * math.pi * 1760.0 * t);
    out[i] = (wave * env * 14000).round().clamp(-32767, 32767);
  }
  return out;
}

/// Soft low-pitch double pulse (E4 -> B4), 340 ms.
List<int> _generateSoft() {
  const int samples = (_sampleRate * 0.34) ~/ 1;
  final List<int> out = List<int>.filled(samples, 0);
  for (int i = 0; i < samples; i++) {
    final double t = i / _sampleRate;
    final double s1 = _tone(t, 329.63, 0.0, 0.18) * 0.7;
    final double s2 = _tone(t, 493.88, 0.10, 0.24) * 0.65;
    out[i] = ((s1 + s2) * 12000).round().clamp(-32767, 32767);
  }
  return out;
}

double _tone(double t, double freq, double start, double dur) {
  if (t < start || t > start + dur) {
    return 0.0;
  }
  final double local = t - start;
  final double attack = math.min(1.0, local / 0.01);
  final double decay = math.exp(-local * 10.0);
  return math.sin(2 * math.pi * freq * local) * attack * decay;
}

Uint8List _encodeWav(List<int> pcm) {
  final int dataSize = pcm.length * 2;
  final ByteData header = ByteData(44);
  // RIFF
  header.setUint32(0, 0x52494646, Endian.big);
  header.setUint32(4, 36 + dataSize, Endian.little);
  header.setUint32(8, 0x57415645, Endian.big); // WAVE
  // fmt
  header.setUint32(12, 0x666d7420, Endian.big);
  header.setUint32(16, 16, Endian.little); // PCM chunk size
  header.setUint16(20, 1, Endian.little); // PCM format
  header.setUint16(22, 1, Endian.little); // mono
  header.setUint32(24, _sampleRate, Endian.little);
  header.setUint32(28, _sampleRate * 2, Endian.little); // byte rate
  header.setUint16(32, 2, Endian.little); // block align
  header.setUint16(34, 16, Endian.little); // bits per sample
  // data
  header.setUint32(36, 0x64617461, Endian.big);
  header.setUint32(40, dataSize, Endian.little);

  final Uint8List bytes = Uint8List(44 + dataSize);
  bytes.setRange(0, 44, header.buffer.asUint8List());
  final ByteData body = ByteData.sublistView(bytes, 44);
  for (int i = 0; i < pcm.length; i++) {
    body.setInt16(i * 2, pcm[i], Endian.little);
  }
  return bytes;
}
