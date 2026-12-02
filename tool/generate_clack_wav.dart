// One-off generator for the lid-close "clack" SFX (MEDIREM_SPEC.md §2 motion table).
//
// Original, self-synthesised audio (no third-party asset / licence): a triangle
// wave whose frequency sweeps 220 Hz -> 70 Hz over 80 ms, with an exponential
// amplitude envelope (peak gain 0.18, ~120 ms decay). Mono PCM16 @ 44.1 kHz,
// ~0.2 s total.
//
// Run once (output is committed):  dart run tool/generate_clack_wav.dart
//
// This is a build-time dev tool only; it is never shipped in the app.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

void main() {
  const int sampleRate = 44100;
  const double durationSec = 0.2;
  const double sweepSec = 0.08; // 220 -> 70 Hz over 80 ms
  const double startHz = 220.0;
  const double endHz = 70.0;
  const double peakGain = 0.18;
  const double decayTau = 0.023; // ~decays to ~0.001 by ~120 ms

  final int sampleCount = (durationSec * sampleRate).round();
  final Int16List samples = Int16List(sampleCount);

  double phase = 0.0;
  for (int i = 0; i < sampleCount; i++) {
    final double t = i / sampleRate;
    final double freq = t < sweepSec
        ? startHz * math.pow(endHz / startHz, t / sweepSec).toDouble()
        : endHz;
    phase += 2 * math.pi * freq / sampleRate;
    // Triangle wave from the sine phase.
    final double tri = (2 / math.pi) * math.asin(math.sin(phase));
    final double env = peakGain * math.exp(-t / decayTau);
    final double s = (env * tri).clamp(-1.0, 1.0);
    samples[i] = (s * 32767).round().clamp(-32768, 32767);
  }

  final int dataBytes = samples.length * 2;
  final BytesBuilder b = BytesBuilder();
  void writeStr(String s) => b.add(s.codeUnits);
  void writeU32(int v) {
    final d = ByteData(4)..setUint32(0, v, Endian.little);
    b.add(d.buffer.asUint8List());
  }

  void writeU16(int v) {
    final d = ByteData(2)..setUint16(0, v, Endian.little);
    b.add(d.buffer.asUint8List());
  }

  writeStr('RIFF');
  writeU32(36 + dataBytes);
  writeStr('WAVE');
  writeStr('fmt ');
  writeU32(16); // PCM fmt chunk size
  writeU16(1); // audio format = PCM
  writeU16(1); // channels = mono
  writeU32(sampleRate);
  writeU32(sampleRate * 2); // byte rate (mono * 2 bytes)
  writeU16(2); // block align
  writeU16(16); // bits per sample
  writeStr('data');
  writeU32(dataBytes);
  b.add(samples.buffer.asUint8List());

  final Directory dir = Directory('assets/sounds');
  dir.createSync(recursive: true);
  final File out = File('assets/sounds/clack.wav');
  out.writeAsBytesSync(b.toBytes());
  stdout.writeln('Wrote ${out.path} (${b.length} bytes, $sampleCount samples)');
}
