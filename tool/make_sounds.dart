// Generates the app's sound effects, so they are original and licence-free.
// Run from the project root: dart run tool/make_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 22050;

void main() {
  _write('tap', [(660, 0.0, 0.10)]);
  _write('success', [(523, 0.0, 0.3), (659, 0.13, 0.3), (784, 0.26, 0.5)]);
}

/// Each note is (frequency in Hz, start in s, length in s).
void _write(String name, List<(double, double, double)> notes) {
  final seconds = notes.map((n) => n.$2 + n.$3).reduce(max);
  final samples = Float64List((seconds * _rate).ceil());
  for (final (frequency, start, length) in notes) {
    final first = (start * _rate).round();
    for (var i = 0; i < length * _rate && first + i < samples.length; i++) {
      final t = i / _rate;
      final envelope = min(1, t / 0.008) * pow(1 - t / length, 2);
      samples[first + i] += 0.3 * envelope * sin(2 * pi * frequency * t);
    }
  }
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
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    final value = (samples[i].clamp(-1, 1) * 32767).round();
    data.setInt16(44 + i * 2, value, Endian.little);
  }
  File('assets/sounds/$name.wav').writeAsBytesSync(data.buffer.asUint8List());
}
