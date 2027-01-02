import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
import 'package:sano_sathi/features/tracing/domain/letter_strokes.dart';
import 'package:sano_sathi/features/tracing/domain/trace_items.dart';
import 'package:sano_sathi/features/tracing/domain/trace_scorer.dart';
import 'package:sano_sathi/features/tracing/presentation/drawing_board.dart';
import 'package:sano_sathi/features/tracing/presentation/drawing_options.dart';
import 'package:sano_sathi/features/tracing/presentation/free_drawing_screen.dart';
import 'package:sano_sathi/features/tracing/presentation/glyph.dart';
import 'package:sano_sathi/features/tracing/presentation/stroke_letter.dart';
import 'package:sano_sathi/features/tracing/presentation/trace_screen.dart';

import 'support.dart';

/// A plain vertical bar down the middle, like the letter I.
final _bar = [
  for (var y = 20.0; y <= 180; y += 5)
    for (var x = 92.0; x <= 108; x += 4) Point(x, y),
];

/// Characters that the app has no strokes for.
final _unknown = [
  for (final letter in const ['ॐ', 'ऽ'])
    LearningItem(
      id: 'nepali_$letter',
      english: '',
      nepali: letter,
      visual: LetterVisual(letter),
    ),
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
    final items = _unknown;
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
    expect(app.audio.spoken.last.$1, 'ॐ');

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
    expect(app.progress.value.completions, {'trace_nepali_ॐ': 1});

    await tapOn(tester, find.byTooltip('अर्को'));
    expect(find.text('एकदम राम्रो!'), findsNothing);
    expect(app.audio.spoken.last.$1, 'ऽ');
  });

  test(
    'everything that is traced has its strokes, and they can be followed',
    () {
      final glyphs = {
        for (final category in traceCategories)
          for (final item in traceItems(category, LearningLevel.ukg))
            for (final language in AppLanguage.values) glyphOf(item, language),
      };
      expect(glyphs, containsAll(['A', 'Z', '100', 'अ', 'क्ष', 'ज्ञ', '१००']));
      for (final glyph in glyphs) {
        expect(hasStrokes(glyph), isTrue, reason: glyph);
        final letter = StrokeLetter(glyph);
        for (final line in letter.strokes) {
          // Measured along the line: the handles of a curve lie outside it.
          for (var d = 0.0; d <= line.length; d += 3) {
            final x = line.getTangentForOffset(d)!.position.dx;
            expect(x - letter.width / 2, greaterThan(0), reason: glyph);
            expect(x + letter.width / 2, lessThan(traceBox), reason: glyph);
          }
        }
        // Following every stroke from its start finishes the letter.
        while (!letter.isComplete) {
          final line = letter.strokes[letter.current];
          final before = letter.current;
          for (var d = 0.0; d <= line.length + 4; d += 4) {
            letter.follow(
              line.getTangentForOffset(min(d, line.length))!.position,
            );
            if (letter.current != before) break;
          }
          expect(letter.current, before + 1, reason: glyph);
        }
      }
      expect(hasStrokes('ॐ'), isFalse);
    },
  );

  testWidgets('a Nepali letter is followed stroke by stroke', (tester) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    final items = traceItems(LearningCategory.nepaliLetters, LearningLevel.ukg);
    final ka = items.indexWhere((item) => item.id == 'nepali_क');
    await tester.pumpWidget(
      app.wrap(
        MaterialApp(
          home: TraceScreen(items: items, startAt: ka, color: Colors.red),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = tester.getRect(find.byType(DrawingBoard));
    for (final line in StrokeLetter('क').strokes) {
      expect(app.progress.value.stars, 0);
      Offset at(double d) =>
          board.topLeft +
          line.getTangentForOffset(d)!.position * (board.width / traceBox);
      final finger = await tester.startGesture(at(0));
      for (var d = 0.0; d <= line.length; d += 6) {
        await finger.moveTo(at(d));
        await tester.pump();
      }
      await finger.up();
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(app.progress.value.completions, {'trace_nepali_क': 1});
  });

  test('a stroke has to be followed from its start', () {
    final letter = StrokeLetter('L');
    final line = letter.strokes.single;
    letter.follow(line.getTangentForOffset(line.length)!.position);
    expect(letter.done, 0);
    letter.follow(const Offset(195, 5));
    expect(letter.done, 0);
    letter.follow(line.getTangentForOffset(20)!.position);
    expect(letter.done, closeTo(20, 2));
  });

  testWidgets('following the strokes of a letter fills it and earns a star', (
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
        MaterialApp(
          home: TraceScreen(items: items, startAt: 0, color: Colors.red),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(app.audio.spoken.last.$1, 'A for Apple');
    final board = tester.getRect(find.byType(DrawingBoard));
    final letter = StrokeLetter('A');
    for (final line in letter.strokes) {
      expect(app.progress.value.stars, 0);
      Offset at(double d) =>
          board.topLeft +
          line.getTangentForOffset(d)!.position * (board.width / traceBox);
      final finger = await tester.startGesture(at(0));
      for (var d = 0.0; d <= line.length; d += 6) {
        await finger.moveTo(at(d));
        await tester.pump();
      }
      await finger.up();
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(app.progress.value.completions, {'trace_english_A': 1});
    expect(find.text('एकदम राम्रो!'), findsOneWidget);
    await tapOn(tester, find.byTooltip('सबै मेटाऊ'));
    expect(find.text('एकदम राम्रो!'), findsNothing);
    expect(tester.takeException(), isNull);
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
            home: TraceScreen(items: _unknown, startAt: 0, color: Colors.red),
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
