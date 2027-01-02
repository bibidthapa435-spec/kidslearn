import 'dart:math';
import 'dart:ui';

import '../domain/letter_strokes.dart';
import '../domain/trace_scorer.dart';

/// A letter made of strokes, and how far a child has followed them. Everything
/// is measured in a [traceBox] square.
class StrokeLetter {
  StrokeLetter(String glyph) {
    final characters = charactersOf(glyph);
    // Numbers with more digits stand side by side, each a little smaller.
    final size = traceBox / (1 + (characters.length - 1) * 0.72);
    for (final (i, character) in characters.indexed) {
      final corner = Offset(i * size * 0.72, (traceBox - size) / 2);
      for (final stroke in strokesOf(character)!) {
        strokes.add(_parse(stroke, corner, size / 100).computeMetrics().single);
      }
    }
    // Nepali letters have more lines, closer together, so theirs are thinner.
    final latin = letterStrokes.containsKey(characters.first);
    width = size * (latin ? 0.17 : 0.105);
  }

  final strokes = <PathMetric>[];

  /// How thick the letter is.
  late final double width;

  /// The stroke being written, and how much of it is done.
  int current = 0;
  double done = 0;

  bool get isComplete => current >= strokes.length;

  /// Where the finger should be now.
  Offset? get next =>
      isComplete ? null : strokes[current].getTangentForOffset(done)!.position;

  /// Follows a finger at [at]. It has to be near the line, and just ahead of
  /// what is done, so that the order and the direction are learned. True when
  /// a stroke has been finished.
  bool follow(Offset at) {
    if (isComplete) return false;
    final line = strokes[current];
    final reach = max(20.0, width * 0.95);
    var best = reach;
    double? found;
    for (var d = done; d <= min(line.length, done + traceBox * 0.2); d += 2) {
      final distance = (line.getTangentForOffset(d)!.position - at).distance;
      if (distance < best) (best, found) = (distance, d);
    }
    if (found == null) return false;
    done = found;
    // The end is rounded, so a finger need not reach it exactly.
    if (done < line.length - max(5, width * 0.3)) return false;
    current++;
    done = 0;
    return true;
  }

  void clear() {
    current = 0;
    done = 0;
  }

  static Path _parse(String commands, Offset corner, double scale) {
    final path = Path();
    // Many short lines stand for a curve, so it is drawn round between them.
    final points = commands.split(' L');
    if (points.length > 6) {
      final line = [
        for (final point in points)
          if (point.replaceFirst('M', '').split(' ') case [final x, final y])
            corner + Offset(double.parse(x), double.parse(y)) * scale,
      ];
      path.moveTo(line.first.dx, line.first.dy);
      for (var i = 1; i < line.length - 1; i++) {
        final next = i == line.length - 2
            ? line.last
            : (line[i] + line[i + 1]) / 2;
        path.quadraticBezierTo(line[i].dx, line[i].dy, next.dx, next.dy);
      }
      return path;
    }
    for (final match in RegExp(r'([MLC])([^MLC]*)').allMatches(commands)) {
      final n = [
        for (final (i, v) in match[2]!.trim().split(' ').indexed)
          double.parse(v) * scale + (i.isEven ? corner.dx : corner.dy),
      ];
      switch (match[1]) {
        case 'M':
          path.moveTo(n[0], n[1]);
        case 'L':
          path.lineTo(n[0], n[1]);
        default:
          path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      }
    }
    return path;
  }
}
