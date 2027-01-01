// Generates the app's sounds and music, so they are original and licence-free.
// Run from the project root: dart run tool/make_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// Frequency in Hz, start in s, length in s, loudness from 0 to 1.
typedef _Note = (double, double, double, double);

void main() {
  _write('tap', [(660, 0, 0.1, 1)], peak: 0.2);
  _write('correct', [(523, 0, 0.3, 1), (784, 0.12, 0.45, 1)], peak: 0.45);
  // Two soft, low notes: "not that one", never a buzzer.
  _write('wrong', [(330, 0, 0.25, 1), (294, 0.14, 0.35, 0.8)], peak: 0.25);
  _write('star', [
    for (final (i, hz) in const [1047.0, 1319.0, 1568.0, 2093.0].indexed)
      (hz, i * 0.08, 0.5, 0.8),
  ], peak: 0.35);
  _write('badge', [
    (523, 0, 0.25, 1),
    (523, 0.18, 0.25, 1),
    (784, 0.36, 0.9, 1),
    (659, 0.36, 0.9, 0.7),
    (1047, 0.55, 1, 0.8),
  ], peak: 0.45);
  _write('finish', [
    for (final (i, hz) in const [392.0, 523.0, 659.0, 784.0].indexed)
      (hz, i * 0.13, 0.4, 1),
    for (final hz in const [523.0, 659.0, 1047.0]) (hz, 0.55, 0.8, 0.8),
  ], peak: 0.45);
  _write('music', _music(), peak: 0.35, rate: 11025);
}

/// A slow music box on five notes that always sound well together. It is a
/// minute long and ends in silence, so the repeat is hard to notice.
List<_Note> _music() {
  const beat = 0.75;
  const scale = [392.0, 440.0, 523.25, 587.33, 659.25, 783.99, 880.0];
  const basses = [130.81, 110.0, 174.61, 196.0];
  final random = Random(7);
  final notes = <_Note>[];
  var at = 3;
  for (var bar = 0; bar < 20; bar++) {
    final start = bar * 4 * beat;
    notes.add((basses[bar % 4], start, 2.8, 0.7));
    notes.add((basses[bar % 4] * 1.5, start + 2 * beat, 1.4, 0.35));
    for (var step = 0; step < 4; step++) {
      // Rests leave room to breathe.
      if (step > 0 && random.nextInt(3) == 0) continue;
      at = (at + random.nextInt(5) - 2).clamp(0, scale.length - 1);
      notes.add((scale[at], start + step * beat, 1.6, step == 0 ? 0.6 : 0.45));
    }
  }
  return notes..add((261.63, 80 * beat, 3, 0.6));
}

void _write(
  String name,
  List<_Note> notes, {
  required double peak,
  int rate = 22050,
}) {
  final seconds = notes.map((n) => n.$2 + n.$3).reduce(max);
  final samples = Float64List((seconds * rate).ceil());
  for (final (frequency, start, length, loudness) in notes) {
    final first = (start * rate).round();
    for (var i = 0; i < length * rate && first + i < samples.length; i++) {
      final t = i / rate;
      // A soft start and a long fade, with a little warmth an octave up.
      final envelope = min(1, t / 0.01) * pow(1 - t / length, 2);
      final angle = 2 * pi * frequency * t;
      samples[first + i] +=
          loudness * envelope * (sin(angle) + 0.15 * sin(2 * angle));
    }
  }
  final loudest = samples.fold(0.0, (m, s) => max(m, s.abs()));
  final data = ByteData(44 + samples.length * 2);
  void text(int at, String s) {
    for (var i = 0; i < s.length; i++) {
      data.setUint8(at + i, s.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final value = (samples[i] / loudest * peak * 32767).round();
    data.setInt16(44 + i * 2, value, Endian.little);
  }
  File('assets/sounds/$name.wav').writeAsBytesSync(data.buffer.asUint8List());
}
