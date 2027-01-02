// Generates the app's sound effects, so they are original and licence-free.
// Run from the project root: dart run tool/make_sounds.dart
//
// What each one is for is in docs/SOUNDS.md. The names are those of
// `SoundEffect` in lib/core/services/sound_effect.dart.
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

enum _Kind {
  /// Rings and fades like a toy xylophone.
  pluck,

  /// Rings longer and brighter, for magic.
  bell,

  /// Holds its note, for pops, boings and slide whistles.
  whistle,

  /// A soft toy trumpet.
  horn,

  /// Moving air, for whooshes and swipes.
  air,

  /// A short puff, for bursts and claps.
  puff,
}

/// One cartoon noise, which slides when [to] is set.
class _Note {
  const _Note(
    this.hz,
    this.start,
    this.length, {
    this.to,
    this.loud = 1,
    this.wobble = 0,
    this.kind = _Kind.pluck,
  });

  final double hz;

  /// The pitch it slides to.
  final double? to;
  final double start;
  final double length;
  final double loud;

  /// How far the pitch shakes, as a part of itself. It settles like a spring.
  final double wobble;
  final _Kind kind;
}

const _bell = _Kind.bell;
const _whistle = _Kind.whistle;
const _horn = _Kind.horn;
const _air = _Kind.air;
const _puff = _Kind.puff;

void main() {
  _touches();
  _learning();
  _feedback();
  _rewards();
  _celebrations();
}

/// Heard hundreds of times a day, so these are the shortest and the quietest.
void _touches() {
  // A bubble pops.
  _write('ui/tap', const [
    _Note(380, 0, 0.09, to: 1150, kind: _whistle),
  ], peak: 0.2);
  // Two fingers on a wooden toy.
  _write('ui/navigate', const [
    _Note(587, 0, 0.11),
    _Note(880, 0.05, 0.13, loud: 0.6),
  ], peak: 0.24);
  // A breeze that falls away.
  _write('ui/back', const [
    _Note(2300, 0, 0.28, to: 480, kind: _air),
    _Note(700, 0.02, 0.22, to: 400, loud: 0.1, kind: _whistle),
  ], peak: 0.3);
  // "Here we go!"
  _write('ui/play', const [
    _Note(392, 0, 0.12, to: 784, loud: 0.55, kind: _whistle),
    _Note(784, 0.1, 0.2),
    _Note(988, 0.2, 0.2),
    _Note(1319, 0.3, 0.35),
  ], peak: 0.32);
  // Two little bubbles, going up.
  _write('ui/next', const [
    _Note(520, 0, 0.07, to: 1040, kind: _whistle),
    _Note(780, 0.07, 0.08, to: 1560, loud: 0.8, kind: _whistle),
  ], peak: 0.2);
  // A page swept back.
  _write('ui/previous', const [
    _Note(700, 0, 0.17, to: 2400, kind: _air),
    _Note(1000, 0.02, 0.14, to: 560, loud: 0.3, kind: _whistle),
  ], peak: 0.26);
  // Tick-tock.
  _write('ui/toggle', const [
    _Note(1500, 0, 0.03),
    _Note(1000, 0.035, 0.045),
  ], peak: 0.24);
  // A small wooden lock that stays shut.
  _write('ui/locked', const [
    _Note(247, 0, 0.1),
    _Note(1760, 0, 0.05, loud: 0.15, kind: _bell),
    _Note(208, 0.12, 0.16),
    _Note(1480, 0.12, 0.06, loud: 0.15, kind: _bell),
  ], peak: 0.3);
}

void _learning() {
  // A question pops up.
  _write('learning/question', const [
    _Note(330, 0, 0.11, to: 660, kind: _whistle),
    _Note(988, 0.08, 0.25, loud: 0.35, kind: _bell),
  ], peak: 0.22);
  // One bubble, which dips and then bursts.
  _write('learning/select', const [
    _Note(880, 0, 0.045, to: 440, loud: 0.7, kind: _whistle),
    _Note(440, 0.04, 0.07, to: 1320, kind: _whistle),
  ], peak: 0.2);
  // "Hmm?" and then an idea.
  _write(
    'learning/hint',
    const [
      _Note(659, 0, 0.4, kind: _bell),
      _Note(831, 0.12, 0.4, kind: _bell),
      _Note(1047, 0.24, 0.4, kind: _bell),
      _Note(1319, 0.36, 0.5, kind: _bell),
      _Note(880, 0.5, 0.3, to: 1320, loud: 0.2, wobble: 0.04, kind: _whistle),
    ],
    peak: 0.28,
    echo: true,
  );
  // A card turns over.
  _write('learning/flip', const [
    _Note(3200, 0, 0.08, to: 1300, kind: _air),
    _Note(620, 0.045, 0.07, loud: 0.5),
  ], peak: 0.28);
  // A piece comes up in the fingers, and lands.
  _write('learning/lift', const [
    _Note(300, 0, 0.08, to: 520, kind: _whistle),
    _Note(1047, 0.05, 0.08, loud: 0.3),
  ], peak: 0.2);
  _write('learning/drop', const [
    _Note(560, 0, 0.08, to: 240, kind: _whistle),
    _Note(330, 0.05, 0.15, loud: 0.8),
  ], peak: 0.26);
  // A balloon bursts, like a cork and not like a bang.
  _write('learning/balloon', const [
    _Note(1500, 0, 0.07, loud: 0.5, kind: _puff),
    _Note(1100, 0, 0.1, to: 180, kind: _whistle),
    _Note(1568, 0.07, 0.16, loud: 0.3),
  ], peak: 0.32);
  // A crayon is chosen: a scratch and a note.
  _write('learning/crayon', const [
    _Note(2600, 0, 0.06, to: 3200, loud: 0.5, kind: _air),
    _Note(1175, 0.03, 0.12),
  ], peak: 0.22);
  // Rub, rub, rub.
  _write('learning/eraser', const [
    _Note(1200, 0, 0.11, to: 2200, kind: _air),
    _Note(2200, 0.12, 0.11, to: 1200, kind: _air),
    _Note(1200, 0.24, 0.11, to: 2200, kind: _air),
  ], peak: 0.26);
  // The last line is sucked back in.
  _write('learning/undo', const [
    _Note(1100, 0, 0.12, to: 480, kind: _whistle),
    _Note(480, 0.12, 0.06, to: 600, loud: 0.7, kind: _whistle),
  ], peak: 0.2);
  // Everything is swept off the page.
  _write('learning/clear', const [
    _Note(500, 0, 0.34, to: 3000, kind: _air),
    _Note(1568, 0.1, 0.2, loud: 0.4),
    _Note(1319, 0.17, 0.2, loud: 0.4),
    _Note(1047, 0.24, 0.2, loud: 0.4),
    _Note(784, 0.31, 0.2, loud: 0.4),
  ], peak: 0.28);
  // A spring, for the friend who jumps.
  _write('learning/boing', const [
    _Note(170, 0, 0.6, to: 430, wobble: 0.28, kind: _whistle),
  ], peak: 0.32);
  // A toy goes back in its box.
  _write('learning/away', const [
    _Note(1300, 0, 0.34, to: 300, wobble: 0.05, kind: _whistle),
    _Note(262, 0.33, 0.16),
  ], peak: 0.22);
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
    _write('learning/note${i + 1}', [_Note(hz, 0, 1.1)], peak: 0.45);
  }
}

void _feedback() {
  // A hop up, then a magic ding.
  _write(
    'feedback/correct',
    const [
      _Note(420, 0, 0.12, to: 940, loud: 0.5, kind: _whistle),
      _Note(1047, 0.1, 0.5, kind: _bell),
      _Note(1568, 0.18, 0.6, loud: 0.8, kind: _bell),
      _Note(2093, 0.26, 0.5, loud: 0.35, kind: _bell),
    ],
    peak: 0.4,
    echo: true,
  );
  // "Boop-boop?" It ends by going up, so it asks for another try.
  _write('feedback/wrong', const [
    _Note(330, 0, 0.15, to: 294, kind: _whistle),
    _Note(294, 0.19, 0.2, to: 330, loud: 0.8, kind: _whistle),
  ], peak: 0.24);
}

void _rewards() {
  // Fairy dust.
  _write(
    'rewards/star',
    [
      for (final (i, hz) in const [
        1047.0,
        1319.0,
        1568.0,
        1760.0,
        2093.0,
        2637.0,
        3136.0,
      ].indexed)
        _Note(hz, i * 0.06, 0.45, loud: 0.9 - i * 0.07, kind: _bell),
    ],
    peak: 0.34,
    echo: true,
  );
  // A slide whistle up to "ta-daa!".
  _write('rewards/badge', const [
    _Note(440, 0, 0.42, to: 1500, loud: 0.5, kind: _whistle),
    _Note(784, 0.45, 0.16),
    _Note(523, 0.62, 1, loud: 0.8),
    _Note(659, 0.62, 1, loud: 0.8),
    _Note(784, 0.62, 1, loud: 0.8),
    _Note(1047, 0.62, 1.1),
    _Note(2093, 0.8, 0.6, loud: 0.4),
  ], peak: 0.42);
  // A key turns, and light pours out.
  _write(
    'rewards/unlock',
    [
      const _Note(247, 0, 0.06, loud: 0.7),
      const _Note(330, 0.08, 0.08, loud: 0.7),
      for (final (i, hz) in const [
        523.0,
        659.0,
        784.0,
        1047.0,
        1319.0,
        1568.0,
        2093.0,
      ].indexed)
        _Note(hz, 0.2 + i * 0.055, 0.4, loud: 0.55, kind: _bell),
      const _Note(1047, 0.64, 0.8, loud: 0.8, kind: _bell),
      const _Note(1319, 0.64, 0.8, loud: 0.6, kind: _bell),
      const _Note(1568, 0.64, 0.8, loud: 0.6, kind: _bell),
    ],
    peak: 0.36,
    echo: true,
  );
  // Hop, hop, higher every day.
  _write('rewards/streak', const [
    _Note(165, 0, 0.2, loud: 0.6),
    _Note(659, 0, 0.15),
    _Note(659, 0.13, 0.15),
    _Note(165, 0.26, 0.2, loud: 0.6),
    _Note(988, 0.26, 0.22),
    _Note(784, 0.45, 0.15),
    _Note(220, 0.58, 0.5, loud: 0.6),
    _Note(1319, 0.58, 0.6),
    _Note(988, 0.58, 0.6, loud: 0.5),
    _Note(660, 0.58, 0.25, to: 1980, loud: 0.3, kind: _whistle),
    _Note(1500, 0.58, 0.3, to: 4000, loud: 0.25, kind: _air),
  ], peak: 0.38);
}

void _celebrations() {
  // Everything answered: a skipping tune with a pop at the end.
  _write('celebration/finish', const [
    _Note(523, 0, 0.3),
    _Note(659, 0.13, 0.3),
    _Note(784, 0.26, 0.3),
    _Note(659, 0.42, 0.25, loud: 0.8),
    _Note(784, 0.55, 0.3),
    _Note(1047, 0.7, 0.6),
    _Note(523, 0.7, 0.6, loud: 0.6),
    _Note(500, 0.98, 0.1, to: 1400, loud: 0.6, kind: _whistle),
  ], peak: 0.4);
  // A level is done: a dance, a big chord and sparkles.
  _write(
    'celebration/level',
    const [
      _Note(784, 0, 0.25),
      _Note(784, 0.16, 0.25),
      _Note(880, 0.32, 0.25),
      _Note(784, 0.48, 0.25),
      _Note(988, 0.64, 0.3),
      _Note(1047, 0.9, 0.9),
      _Note(131, 0, 0.35, loud: 0.7),
      _Note(175, 0.32, 0.35, loud: 0.7),
      _Note(196, 0.64, 0.3, loud: 0.7),
      _Note(131, 0.9, 0.8, loud: 0.8),
      _Note(523, 0.9, 0.8, loud: 0.5),
      _Note(659, 0.9, 0.8, loud: 0.5),
      _Note(784, 0.9, 0.8, loud: 0.5),
      _Note(2093, 1.1, 0.4, loud: 0.3, kind: _bell),
      _Note(2637, 1.2, 0.4, loud: 0.25, kind: _bell),
      _Note(3136, 1.3, 0.4, loud: 0.2, kind: _bell),
      _Note(600, 1.55, 0.1, to: 1700, loud: 0.45, kind: _whistle),
    ],
    peak: 0.42,
    echo: true,
  );
  // A game is won: toy trumpets, drums and fairy dust.
  _write('celebration/victory', const [
    _Note(392, 0, 0.13, kind: _horn),
    _Note(523, 0.15, 0.13, kind: _horn),
    _Note(659, 0.3, 0.13, kind: _horn),
    _Note(784, 0.45, 0.32, kind: _horn),
    _Note(659, 0.8, 0.13, kind: _horn),
    _Note(784, 0.95, 1.05, kind: _horn),
    _Note(523, 0.95, 1.05, loud: 0.6, kind: _horn),
    _Note(659, 0.95, 1.05, loud: 0.6, kind: _horn),
    _Note(131, 0, 0.3, loud: 0.8),
    _Note(196, 0.45, 0.3, loud: 0.8),
    _Note(131, 0.95, 0.7, loud: 0.9),
    _Note(1800, 0, 0.06, loud: 0.3, kind: _puff),
    _Note(1800, 0.15, 0.06, loud: 0.2, kind: _puff),
    _Note(1800, 0.3, 0.06, loud: 0.2, kind: _puff),
    _Note(1800, 0.45, 0.08, loud: 0.3, kind: _puff),
    _Note(1800, 0.8, 0.06, loud: 0.2, kind: _puff),
    _Note(1800, 0.95, 0.1, loud: 0.35, kind: _puff),
    _Note(1568, 1.15, 0.4, loud: 0.35, kind: _bell),
    _Note(2093, 1.23, 0.4, loud: 0.3, kind: _bell),
    _Note(2637, 1.31, 0.4, loud: 0.25, kind: _bell),
    _Note(3136, 1.39, 0.5, loud: 0.2, kind: _bell),
    _Note(500, 1.75, 0.35, to: 1900, loud: 0.3, kind: _whistle),
    _Note(600, 2.13, 0.1, to: 1800, loud: 0.7, kind: _whistle),
  ], peak: 0.4);
  // The day's goal: a little march with claps.
  _write(
    'celebration/goal',
    const [
      _Note(659, 0, 0.25),
      _Note(784, 0.2, 0.25),
      _Note(1047, 0.4, 0.25),
      _Note(988, 0.6, 0.25),
      _Note(880, 0.8, 0.25),
      _Note(784, 1, 0.35),
      _Note(880, 1.35, 0.2),
      _Note(988, 1.5, 0.2),
      _Note(1047, 1.65, 0.3),
      _Note(1319, 1.95, 1),
      _Note(131, 0, 0.35, loud: 0.8),
      _Note(262, 0.2, 0.2, loud: 0.5),
      _Note(196, 0.4, 0.35, loud: 0.8),
      _Note(175, 0.6, 0.35, loud: 0.8),
      _Note(262, 0.8, 0.2, loud: 0.5),
      _Note(196, 1, 0.35, loud: 0.8),
      _Note(196, 1.35, 0.3, loud: 0.8),
      _Note(247, 1.65, 0.3, loud: 0.6),
      _Note(131, 1.95, 0.9, loud: 0.9),
      _Note(1500, 0.4, 0.07, loud: 0.3, kind: _puff),
      _Note(1500, 0.8, 0.07, loud: 0.3, kind: _puff),
      _Note(1500, 1.35, 0.07, loud: 0.3, kind: _puff),
      _Note(1500, 1.5, 0.07, loud: 0.3, kind: _puff),
      _Note(1500, 1.95, 0.1, loud: 0.35, kind: _puff),
      _Note(523, 1.95, 0.9, loud: 0.3, kind: _horn),
      _Note(659, 1.95, 0.9, loud: 0.3, kind: _horn),
      _Note(784, 1.95, 0.9, loud: 0.3, kind: _horn),
      _Note(2093, 2.15, 0.4, loud: 0.3, kind: _bell),
      _Note(2637, 2.25, 0.4, loud: 0.25, kind: _bell),
      _Note(3136, 2.35, 0.5, loud: 0.2, kind: _bell),
    ],
    peak: 0.4,
    echo: true,
  );
  _write('celebration/welcome', const [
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
    _Note(600, 1.6, 0.1, to: 1700, loud: 0.5, kind: _whistle),
  ], peak: 0.4);
}

/// How loud a note is, [part] of the way through. Each starts softly, so that
/// nothing clicks.
double _envelope(_Kind kind, double t, double part) => switch (kind) {
  _Kind.pluck => min(1, t / 0.004) * exp(-4 * part) * (1 - part),
  _Kind.bell => min(1, t / 0.004) * exp(-3.5 * part) * (1 - part),
  _Kind.whistle => min(1, t / 0.012) * min(1, (1 - part) / 0.35),
  _Kind.horn => min(1, t / 0.025) * min(1, (1 - part) / 0.3),
  _Kind.air => pow(sin(pi * part), 1.5).toDouble(),
  _Kind.puff => min(1, t / 0.003) * exp(-5 * part) * (1 - part),
};

void _write(
  String name,
  List<_Note> notes, {
  required double peak,
  bool echo = false,
}) {
  const rate = 22050;
  final seconds =
      notes.map((n) => n.start + n.length).reduce(max) + (echo ? 0.25 : 0);
  var samples = Float64List((seconds * rate).ceil());
  // The same noise every time, so that making them again changes no file.
  final random = Random(5);
  for (final note in notes) {
    final first = (note.start * rate).round();
    var angle = 0.0;
    // The air moving through a narrow gap: what has passed, and how fast.
    var low = 0.0, band = 0.0;
    for (var i = 0; i < note.length * rate && first + i < samples.length; i++) {
      final t = i / rate;
      final part = t / note.length;
      final slide = pow((note.to ?? note.hz) / note.hz, part);
      final shake = 1 + note.wobble * (1 - part) * sin(2 * pi * 13 * t);
      final hz = note.hz * slide * shake;
      angle += 2 * pi * hz / rate;
      // A part too high for the file would come out as a wrong, harsh note.
      double over(double times) =>
          hz * times < rate * 0.45 ? sin(times * angle) : 0;
      double noise() {
        final f = 2 * sin(pi * min(hz, rate * 0.2) / rate);
        low += f * band;
        band += f * (random.nextDouble() * 2 - 1 - low - 0.7 * band);
        return band;
      }

      final wave = switch (note.kind) {
        _Kind.pluck =>
          sin(angle) +
              0.3 * over(2) * (1 - part) +
              0.18 * over(4) * exp(-9 * part),
        _Kind.bell =>
          sin(angle) +
              0.22 * over(2) +
              0.16 * over(2.76) * exp(-6 * part) +
              0.08 * over(5.4) * exp(-12 * part),
        _Kind.whistle => sin(angle) + 0.3 * over(2) * (1 - part),
        _Kind.horn =>
          0.6 *
              (sin(angle) +
                  0.5 * over(2) +
                  0.35 * over(3) +
                  0.18 * over(4) +
                  0.1 * over(5)),
        _Kind.air || _Kind.puff => noise(),
      };
      samples[first + i] += note.loud * _envelope(note.kind, t, part) * wave;
    }
  }
  if (echo) {
    final dry = samples;
    samples = Float64List.fromList(dry);
    for (final (delay, loud) in const [(0.09, 0.26), (0.18, 0.12)]) {
      final late = (delay * rate).round();
      for (var i = late; i < samples.length; i++) {
        samples[i] += dry[i - late] * loud;
      }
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
  File('assets/audio/$name.wav')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(data.buffer.asUint8List());
}
