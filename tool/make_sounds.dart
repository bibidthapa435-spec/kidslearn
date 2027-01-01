// Generates the app's sounds and music, so they are original and licence-free.
// Run from the project root: dart run tool/make_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

/// One cartoon noise: a plucked note, or a slide when [to] is set.
class _Note {
  const _Note(
    this.hz,
    this.start,
    this.length, {
    this.to,
    this.loud = 1,
    this.wobble = 0,
    this.pluck = true,
  });

  final double hz;

  /// The pitch it slides to, for pops, boings and slide whistles.
  final double? to;
  final double start;
  final double length;
  final double loud;

  /// How far the pitch shakes, as a part of itself. It settles like a spring.
  final double wobble;

  /// Rings and fades like a toy xylophone. Otherwise it holds, like a whistle.
  final bool pluck;
}

void main() {
  // A bubble pops.
  _write('tap', const [
    _Note(380, 0, 0.09, to: 1150, pluck: false),
  ], peak: 0.22);
  // A hop up, then a bright ding.
  _write('correct', const [
    _Note(420, 0, 0.14, to: 940, loud: 0.7, pluck: false),
    _Note(1047, 0.12, 0.5),
    _Note(1568, 0.2, 0.55, loud: 0.8),
  ], peak: 0.42);
  // A soft, funny "uh-oh", never a buzzer.
  _write('wrong', const [
    _Note(392, 0, 0.16, to: 415, pluck: false),
    _Note(311, 0.2, 0.26, to: 277, pluck: false, loud: 0.9),
  ], peak: 0.24);
  // Fairy dust.
  _write('star', [
    for (final (i, hz) in const [
      1047.0,
      1319.0,
      1568.0,
      1760.0,
      2093.0,
      2637.0,
      3136.0,
    ].indexed)
      _Note(hz, i * 0.06, 0.45, loud: 0.9 - i * 0.07),
  ], peak: 0.34);
  // A slide whistle up to "ta-daa!".
  _write('badge', const [
    _Note(440, 0, 0.42, to: 1500, loud: 0.5, pluck: false),
    _Note(784, 0.45, 0.16),
    _Note(523, 0.62, 1, loud: 0.8),
    _Note(659, 0.62, 1, loud: 0.8),
    _Note(784, 0.62, 1, loud: 0.8),
    _Note(1047, 0.62, 1.1),
    _Note(2093, 0.8, 0.6, loud: 0.4),
  ], peak: 0.44);
  // A skipping tune with a pop at the end.
  _write('finish', const [
    _Note(523, 0, 0.3),
    _Note(659, 0.13, 0.3),
    _Note(784, 0.26, 0.3),
    _Note(659, 0.42, 0.25, loud: 0.8),
    _Note(784, 0.55, 0.3),
    _Note(1047, 0.7, 0.6),
    _Note(523, 0.7, 0.6, loud: 0.6),
    _Note(500, 0.98, 0.1, to: 1400, loud: 0.6, pluck: false),
  ], peak: 0.44);
  // A spring, for the friend who jumps.
  _write('boing', const [
    _Note(170, 0, 0.6, to: 430, wobble: 0.28, pluck: false),
  ], peak: 0.36);
  _write('welcome', const [
    // Two hops, a skip down and a big landing.
    _Note(523, 0, 0.3),
    _Note(659, 0.16, 0.3),
    _Note(784, 0.32, 0.3),
    _Note(880, 0.48, 0.3),
    _Note(784, 0.72, 0.25, loud: 0.8),
    _Note(659, 0.88, 0.25, loud: 0.8),
    _Note(784, 1.04, 0.3),
    _Note(1047, 1.28, 0.9),
    _Note(659, 1.28, 0.9, loud: 0.6),
    // Plucked basses underneath.
    _Note(131, 0, 0.35, loud: 0.8),
    _Note(196, 0.32, 0.35, loud: 0.7),
    _Note(175, 0.72, 0.35, loud: 0.7),
    _Note(196, 1.04, 0.3, loud: 0.7),
    _Note(131, 1.28, 0.8, loud: 0.8),
    _Note(600, 1.6, 0.1, to: 1700, loud: 0.5, pluck: false),
  ], peak: 0.42);
  // A toy xylophone.
  for (final (i, hz) in const [
    523.25,
    587.33,
    659.25,
    698.46,
    783.99,
    880.0,
    987.77,
    1046.5,
  ].indexed) {
    _write('note${i + 1}', [_Note(hz, 0, 1.1)], peak: 0.45);
  }
  _write('music', _music(), peak: 0.35, rate: 11025);
}

/// A light, tiptoeing tune on five notes that always sound well together. It is
/// a minute long and ends in silence, so the repeat is hard to notice.
List<_Note> _music() {
  const beat = 0.46;
  const scale = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5];
  const basses = [130.81, 174.61, 110.0, 196.0];
  final random = Random(11);
  final notes = <_Note>[];
  final tune = [
    for (var i = 0; i < 4; i++) [for (var j = 0; j < 8; j++) random.nextInt(6)],
  ];
  const skip = {3, 7};
  for (var bar = 0; bar < 32; bar++) {
    final start = bar * 4 * beat;
    final bass = basses[bar % 4];
    // Tip, toe, tip, toe.
    for (final (step, hz) in [bass, bass * 2, bass * 1.5, bass * 2].indexed) {
      notes.add(
        _Note(hz, start + step * beat, 0.35, loud: step == 0 ? 0.6 : 0.35),
      );
    }
    // Every fourth line rests, leaving room to breathe.
    if (bar % 8 >= 6) continue;
    for (var step = 0; step < 8; step++) {
      if (skip.contains(step) || (bar.isOdd && step.isOdd)) continue;
      // Long, short, long, short makes it skip along.
      final swing = step.isOdd ? 0.1 : 0.0;
      notes.add(
        _Note(
          scale[tune[bar % 4][step]],
          start + (step / 2 + swing) * beat,
          0.5,
          loud: step.isEven ? 0.5 : 0.35,
        ),
      );
    }
  }
  return notes..add(_Note(130.81, 128 * beat, 2, loud: 0.5));
}

void _write(
  String name,
  List<_Note> notes, {
  required double peak,
  int rate = 22050,
}) {
  final seconds = notes.map((n) => n.start + n.length).reduce(max);
  final samples = Float64List((seconds * rate).ceil());
  for (final note in notes) {
    final first = (note.start * rate).round();
    var angle = 0.0;
    for (var i = 0; i < note.length * rate && first + i < samples.length; i++) {
      final t = i / rate;
      final part = t / note.length;
      final slide = pow((note.to ?? note.hz) / note.hz, part);
      final shake = 1 + note.wobble * (1 - part) * sin(2 * pi * 13 * t);
      angle += 2 * pi * note.hz * slide * shake / rate;
      // Both start softly, so that nothing clicks.
      final envelope = note.pluck
          ? min(1, t / 0.004) * exp(-4 * part) * (1 - part)
          : min(1, t / 0.012) * min(1, (1 - part) / 0.35);
      samples[first + i] +=
          note.loud *
          envelope *
          (sin(angle) +
              0.3 * sin(2 * angle) * (1 - part) +
              (note.pluck ? 0.18 * sin(4 * angle) * exp(-9 * part) : 0));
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
