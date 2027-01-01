import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../content/data/number_names.dart';
import '../../content/domain/learning_item.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/trace_scorer.dart';

/// The letter or number a child traces for [item].
String glyphOf(LearningItem item, AppLanguage language) =>
    switch (item.visual) {
      LetterVisual(:final letter) => letter,
      NumberVisual(:final value) =>
        language == AppLanguage.nepali ? nepaliDigits(value) : '$value',
      _ => throw ArgumentError('${item.id} cannot be traced'),
    };

/// A letter's true extent, and the points inside it once it fills the board.
class GlyphShape {
  const GlyphShape(this.ink, this.points);

  /// Where the letter sits before enlarging, in a [traceBox] square.
  final Rect ink;
  final List<Point<double>> points;
}

/// Share of the board that a letter's longer side fills.
const _fill = 0.82;

double _zoomFor(Rect ink) => traceBox * _fill / ink.longestSide;

/// Draws [glyph] in a square. Fonts leave room above and below letters, so
/// with [ink] known the letter is enlarged and centred to fill the board.
void paintGlyph(
  Canvas canvas,
  String glyph,
  Color color,
  double side, {
  Rect? ink,
}) {
  final text = TextPainter(
    text: TextSpan(
      text: glyph,
      style: TextStyle(
        fontSize: 160,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  canvas
    ..save()
    ..scale(side / traceBox);
  if (ink != null) {
    canvas
      ..translate(traceBox / 2, traceBox / 2)
      ..scale(_zoomFor(ink))
      ..translate(-ink.center.dx, -ink.center.dy);
  }
  final scale = min(traceBox * 0.9 / text.width, traceBox / text.height);
  canvas
    ..translate(
      (traceBox - text.width * scale) / 2,
      (traceBox - text.height * scale) / 2,
    )
    ..scale(scale);
  text.paint(canvas, Offset.zero);
  canvas.restore();
  text.dispose();
}

/// Measures [glyph] by drawing it once off screen. Null if nothing was drawn.
Future<GlyphShape?> measureGlyph(String glyph) async {
  final side = traceBox.toInt();
  final recorder = ui.PictureRecorder();
  paintGlyph(Canvas(recorder), glyph, const Color(0xFF000000), traceBox);
  final picture = recorder.endRecording();
  final image = await picture.toImage(side, side);
  final pixels = await image.toByteData();
  picture.dispose();
  image.dispose();
  if (pixels == null) return null;
  final inside = [
    for (var y = 0; y < side; y += 3)
      for (var x = 0; x < side; x += 3)
        if (pixels.getUint8((y * side + x) * 4 + 3) > 127)
          Offset(x.toDouble(), y.toDouble()),
  ];
  if (inside.isEmpty) return null;
  final ink = Rect.fromLTRB(
    inside.map((p) => p.dx).reduce(min),
    inside.map((p) => p.dy).reduce(min),
    inside.map((p) => p.dx).reduce(max) + 1,
    inside.map((p) => p.dy).reduce(max) + 1,
  );
  final zoom = _zoomFor(ink);
  const middle = Offset(traceBox / 2, traceBox / 2);
  return GlyphShape(ink, [
    for (final p in inside)
      if ((p - ink.center) * zoom + middle case final q) Point(q.dx, q.dy),
  ]);
}

final glyphMeasurerProvider = Provider<Future<GlyphShape?> Function(String)>(
  (ref) => measureGlyph,
);
