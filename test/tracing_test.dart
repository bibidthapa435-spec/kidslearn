import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/tracing/domain/trace_scorer.dart';
import 'package:sano_sathi/features/tracing/presentation/drawing_board.dart';
import 'package:sano_sathi/features/tracing/presentation/drawing_options.dart';
import 'package:sano_sathi/features/tracing/presentation/free_drawing_screen.dart';
import 'package:sano_sathi/features/tracing/presentation/glyph.dart';
import 'package:sano_sathi/features/tracing/presentation/trace_screen.dart';

import 'support.dart';

/// A plain vertical bar down the middle, like the letter I.
final _bar = [
  for (var y = 20.0; y <= 180; y += 5)
    for (var x = 92.0; x <= 108; x += 4) Point(x, y),
];

void main() {
  group('scoring', () {
    test('following the letter completes it, even in one fast swipe', () {
      final scorer = TraceScorer(_bar)
        ..begin(const Point(100, 20))
        ..add(const Point(100, 180));
      expect(scorer.coverage, greaterThan(0.95));
      expect(scorer.isComplete, isTrue);
    });

    test(
      'half a letter is not finished, and a second stroke can finish it',
      () {
        final scorer = TraceScorer(_bar)
          ..begin(const Point(100, 20))
          ..add(const Point(100, 90));
        expect(scorer.isComplete, isFalse);
        scorer
          ..begin(const Point(100, 180))
          ..add(const Point(100, 90));
        expect(scorer.isComplete, isTrue);
      },
    );

    test('scribbling over the whole square is not tracing', () {
      final scorer = TraceScorer(_bar)..begin(const Point(0, 0));
      for (var y = 0.0; y <= 200; y += 10) {
        scorer
          ..add(Point(0, y))
          ..add(Point(200, y));
      }
      expect(scorer.coverage, greaterThan(0.95));
      expect(scorer.isComplete, isFalse);
    });

    test('nothing to trace is never complete', () {
      final scorer = TraceScorer(const [])..begin(const Point(1, 1));
      expect(scorer.isComplete, isFalse);
    });
  });

  test('two and three digit tracing waits until UKG', () {
    int count(LearningLevel l) =>
        traceItems(LearningCategory.numbers, l).length;
    expect(LearningLevel.values.map(count), [10, 10, 100]);
  });

  testWidgets('a glyph is enlarged to fill its board', (tester) async {
    final shape = (await tester.runAsync(() => measureGlyph('A')))!;
    final xs = shape.points.map((p) => p.x);
    final ys = shape.points.map((p) => p.y);
    final width = xs.reduce(max) - xs.reduce(min);
    final height = ys.reduce(max) - ys.reduce(min);
    // Centred, and filling most of the board without touching its edge.
    expect(max(width, height), inInclusiveRange(150, 170));
    expect(xs.reduce(min) + width / 2, closeTo(traceBox / 2, 5));
    expect(ys.reduce(min) + height / 2, closeTo(traceBox / 2, 5));
    expect(await tester.runAsync(() => measureGlyph(' ')), isNull);
  });

  testWidgets('tracing a letter earns one star and can move on', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    final items = traceItems(
      LearningCategory.englishLetters,
      LearningLevel.nursery,
    );
    await tester.pumpWidget(
      app.wrap(
        ProviderScope(
          overrides: [
            glyphMeasurerProvider.overrideWithValue(
              (_) async =>
                  GlyphShape(const Rect.fromLTWH(0, 0, 200, 200), _bar),
            ),
          ],
          child: MaterialApp(
            home: TraceScreen(items: items, startAt: 0, color: Colors.red),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(app.audio.spoken.last.$1, 'A. Apple');

    final board = tester.getRect(find.byType(DrawingBoard));
    Future<void> trace() async {
      await tester.dragFrom(
        board.topCenter + Offset(0, board.height * 0.1),
        Offset(0, board.height * 0.8),
      );
      await tester.pumpAndSettle();
    }

    await trace();
    expect(find.text('एकदम राम्रो!'), findsOneWidget);
    await trace();
    expect(app.progress.value.completions, {'trace_english_A': 1});

    await tapOn(tester, find.byTooltip('अर्को'));
    expect(find.text('एकदम राम्रो!'), findsNothing);
    expect(app.audio.spoken.last.$1, 'B. Ball');
  });

  testWidgets('a drawing stays in place when the phone is turned', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    await tester.pumpWidget(
      Harness().wrap(const MaterialApp(home: FreeDrawingScreen())),
    );
    final board = find.byType(DrawingBoard);
    final drawing = tester.widget<DrawingBoard>(board).controller;
    Offset onScreen(Offset point) {
      final (scale, shift) = drawing.fit(tester.getSize(board));
      return point * scale + shift;
    }

    const corner = Offset(30, -30);
    await tester.dragFrom(
      tester.getBottomLeft(board) + corner,
      const Offset(60, 0),
    );
    final before = onScreen(drawing.strokes.first.points.first);

    tester.view.physicalSize = const Size(850, 400);
    await tester.pumpAndSettle();
    final turned = onScreen(drawing.strokes.first.points.first);
    expect((Offset.zero & tester.getSize(board)).contains(turned), isTrue);

    // A stroke made now lands under the finger.
    await tester.dragFrom(
      tester.getTopLeft(board) + const Offset(50, 60),
      const Offset(40, 0),
    );
    final now = onScreen(drawing.strokes.last.points.first);
    expect((now - const Offset(50, 60)).distance, lessThan(0.01));

    tester.view.physicalSize = const Size(400, 850);
    await tester.pumpAndSettle();
    final back = onScreen(drawing.strokes.first.points.first);
    expect((back - before).distance, lessThan(0.01));
  });

  testWidgets('a letter that cannot be measured can still be traced', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    await tester.pumpWidget(
      app.wrap(
        ProviderScope(
          overrides: [
            glyphMeasurerProvider.overrideWithValue(
              (_) async => throw StateError('no picture'),
            ),
          ],
          child: MaterialApp(
            home: TraceScreen(
              items: traceItems(
                LearningCategory.numbers,
                LearningLevel.nursery,
              ),
              startAt: 0,
              color: Colors.red,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(DrawingBoard), const Offset(0, 90));
    await tapOn(tester, find.byTooltip('अर्को'));
    expect(app.progress.value.stars, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('free drawing draws, undoes, erases and clears', (tester) async {
    useScreen(tester, const Size(320, 568));
    await tester.pumpWidget(
      Harness().wrap(const MaterialApp(home: FreeDrawingScreen())),
    );
    final board = find.byType(DrawingBoard);
    final strokes = tester.widget<DrawingBoard>(board).controller.strokes;

    await tester.drag(board, const Offset(40, 20));
    await tapOn(tester, find.byKey(const ValueKey('colors_blue')));
    await tester.drag(board, const Offset(-40, 20));
    expect(strokes, hasLength(2));
    expect(strokes.last.color, isNot(strokes.first.color));

    await tapOn(tester, find.byTooltip('एक पटक पछाडि'));
    expect(strokes, hasLength(1));
    await tapOn(tester, find.byTooltip('मेटाउने'));
    await tester.drag(board, const Offset(40, 20));
    expect(strokes.last.color, isNull);
    await tapOn(tester, find.byTooltip('सबै मेटाऊ'));
    expect(strokes, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
