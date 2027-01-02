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
  const GlyphShape(this.ink, this.points, [this.dots = const []]);

  /// Where the letter sits before enlarging, in a [traceBox] square.
  final Rect ink;
  final List<Point<double>> points;

  /// Along the middle of its lines, to show a child the way.
  final List<Point<double>> dots;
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
  double? edge,
}) {
  // With [edge], only a rim of that width is drawn.
  final rim = edge == null
      ? null
      : (Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = edge);
  final text = TextPainter(
    text: TextSpan(
      text: glyph,
      style: TextStyle(
        locale: const Locale('ne'),
        fontSize: 160,
        fontWeight: FontWeight.w700,
        color: rim == null ? color : null,
        foreground: rim,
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
  List<Point<double>> enlarged(Iterable<Offset> points) => [
    for (final p in points)
      if ((p - ink.center) * zoom + middle case final q) Point(q.dx, q.dy),
  ];
  return GlyphShape(ink, enlarged(inside), enlarged(_middles(inside, zoom)));
}

/// Points along the middle of the lines of a letter, evenly spaced. [inside]
/// is a grid of points three apart.
List<Offset> _middles(List<Offset> inside, double zoom) {
  final depth = {for (final p in inside) p: 1};
  // Each round peels one layer off the letter, so the middle lasts longest.
  for (var layer = 1; ; layer++) {
    final deeper = [
      for (final MapEntry(key: p, value: d) in depth.entries)
        if (d == layer &&
            [
              for (final step in const [
                Offset(3, 0),
                Offset(-3, 0),
                Offset(0, 3),
                Offset(0, -3),
              ])
                depth[p + step] ?? 0,
            ].every((d) => d >= layer))
          p,
    ];
    if (deeper.isEmpty) break;
    for (final p in deeper) {
      depth[p] = layer + 1;
    }
  }
  final deepest = depth.keys.toList()
    ..sort((a, b) => depth[b]!.compareTo(depth[a]!));
  final kept = <Offset>[];
  for (final p in deepest) {
    if (depth[p]! < 2) break;
    if (kept.every((k) => (k - p).distance * zoom > 15)) kept.add(p);
  }
  return kept;
}

final glyphMeasurerProvider = Provider<Future<GlyphShape?> Function(String)>(
  (ref) => measureGlyph,
);
