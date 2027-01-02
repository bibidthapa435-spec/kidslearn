import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/trace_scorer.dart';
import 'drawing_board.dart';
import 'glyph.dart';
import 'stroke_letter.dart';

const _outline = Color(0xFF14181F);
const _guide = Color(0xFF9AA9B8);

void _star(Canvas canvas, Offset at, double r, double turn, Paint paint) =>
    canvas.drawPath(
      Path()..addPolygon([
        for (var i = 0; i < 10; i++)
          at +
              Offset.fromDirection(
                turn - pi / 2 + i * pi / 5,
                i.isOdd ? r * 0.5 : r,
              ),
      ], true),
      paint,
    );

/// Pale stars all over, which only show on what is already painted below.
void _pattern(Canvas canvas, Color color) {
  final random = Random(4);
  final paint = Paint()
    ..color = Color.lerp(color, Colors.white, 0.3)!
    ..blendMode = BlendMode.srcATop;
  for (var y = 6.0; y < traceBox; y += 15) {
    for (var x = 4.0; x < traceBox; x += 16) {
      _star(
        canvas,
        Offset(x + random.nextDouble() * 9, y + random.nextDouble() * 8),
        3.5 + random.nextDouble() * 4.5,
        random.nextDouble() * 2,
        paint,
      );
    }
  }
}

/// White sparks around the finger.
void _sparkle(Canvas canvas, Offset at, int seed) {
  final random = Random(seed);
  final paint = Paint()..color = Colors.white;
  for (var i = 0; i < 12; i++) {
    _star(
      canvas,
      at + Offset(random.nextDouble() * 34 - 17, random.nextDouble() * 34 - 17),
      1.2 + random.nextDouble() * 2.4,
      random.nextDouble(),
      paint,
    );
  }
}

/// A letter to fill with stars, by following its strokes. Grey dots show the
/// way, and an arrow the end.
class StrokeLetterPainter extends CustomPainter {
  StrokeLetterPainter(this.letter, this.color, this.repaint, this.finger)
    : super(repaint: repaint);

  final StrokeLetter letter;
  final Color color;
  final Listenable repaint;

  /// Where the finger is, while it is down.
  final Offset? Function() finger;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.shortestSide / traceBox);
    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void all(Paint paint) {
      for (final line in letter.strokes) {
        canvas.drawPath(line.extractPath(0, line.length), paint);
      }
    }

    final w = letter.width;
    all(pen(_outline, w + 7));
    all(pen(Colors.white, w + 3));

    canvas.saveLayer(const Rect.fromLTWH(0, 0, traceBox, traceBox), Paint());
    for (final (i, line) in letter.strokes.indexed) {
      final end = i < letter.current
          ? line.length
          : i == letter.current
          ? letter.done
          : 0.0;
      if (end > 0) canvas.drawPath(line.extractPath(0, end), pen(color, w - 2));
    }
    _pattern(canvas, color);
    canvas.restore();

    if (!letter.isComplete) _way(canvas, w);
    if (finger() case final at?) _sparkle(canvas, at, at.dx.toInt());
    canvas.restore();
  }

  void _way(Canvas canvas, double w) {
    final line = letter.strokes[letter.current];
    final dot = Paint()..color = _guide;
    final gap = max(9.0, w * 0.42);
    for (var d = letter.done + gap; d < line.length - gap * 0.8; d += gap) {
      canvas.drawCircle(line.getTangentForOffset(d)!.position, w * 0.085, dot);
    }
    final end = line.getTangentForOffset(line.length)!;
    final back = end.vector.direction + pi;
    canvas.drawPath(
      Path()..addPolygon([
        end.position + Offset.fromDirection(back + 0.65, w * 0.36),
        end.position,
        end.position + Offset.fromDirection(back - 0.65, w * 0.36),
      ], false),
      dot
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(StrokeLetterPainter old) =>
      old.letter != letter || old.color != color;
}

/// A letter from the font, to rub over until stars fill it. Used for any
/// character whose strokes the app does not have.
class GlyphLetterPainter extends CustomPainter {
  GlyphLetterPainter(
    this.glyph,
    this.shape,
    this.color,
    this.drawing,
    this.finger,
  ) : super(repaint: drawing);

  final String glyph;
  final GlyphShape? shape;
  final Color color;
  final DrawingController drawing;
  final Offset? Function() finger;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final box = Offset.zero & Size.square(side);
    void letter(Color color, [double? edge]) =>
        paintGlyph(canvas, glyph, color, side, ink: shape?.ink, edge: edge);
    letter(_outline, 15);
    letter(Colors.white, 7);
    letter(Colors.white);
    canvas
      ..save()
      ..scale(side / traceBox);
    for (final dot in shape?.dots ?? const <Point<double>>[]) {
      canvas.drawCircle(Offset(dot.x, dot.y), 1.7, Paint()..color = _guide);
    }
    canvas
      ..restore()
      ..saveLayer(box, Paint());
    drawing.paint(canvas, size);
    canvas
      ..save()
      ..scale(side / traceBox);
    _pattern(canvas, color);
    canvas
      ..restore()
      // What is outside the letter is thrown away.
      ..saveLayer(box, Paint()..blendMode = BlendMode.dstIn);
    letter(_outline);
    canvas
      ..restore()
      ..restore();
    if (finger() case final at?) {
      canvas
        ..save()
        ..scale(side / traceBox);
      _sparkle(canvas, at, at.dx.toInt());
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(GlyphLetterPainter old) =>
      old.glyph != glyph || old.shape != shape || old.color != color;
}
