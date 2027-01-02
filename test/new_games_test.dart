import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/widgets/finished_view.dart';
import 'package:sano_sathi/core/widgets/motion.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/games/domain/spell_game.dart';
import 'package:sano_sathi/features/games/domain/tunes.dart';
import 'package:sano_sathi/features/games/presentation/spell_screen.dart';
import 'package:sano_sathi/features/games/presentation/xylophone_screen.dart';
import 'package:sano_sathi/features/garden/domain/garden.dart';
import 'package:sano_sathi/features/garden/presentation/garden_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/activity.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/quiz/presentation/balloon.dart';
import 'package:sano_sathi/features/quiz/presentation/quiz_screen.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

LearningProgress _stars(int count) {
  var progress = const LearningProgress();
  for (var i = 0; i < count; i++) {
    progress = progress.withCompleted('x$i', DateTime(2027));
  }
  return progress;
}

void main() {
  group('Build a Word', () {
    test('every word can be spelled, letter by letter', () {
      for (final language in AppLanguage.values) {
        for (final level in [LearningLevel.lkg, LearningLevel.ukg]) {
          final words = spellWords(language, level);
          expect(words.length, greaterThanOrEqualTo(4));
          for (var seed = 0; seed < 20; seed++) {
            final game = SpellGame(
              words,
              extraLetters: 2,
              random: Random(seed),
            );
            while (true) {
              expect(game.tray.join(), isNot(game.current.word));
              expect(game.tray, hasLength(game.letters.length + 2));
              while (!game.wordDone) {
                expect(game.place(game.fittingTile!), isTrue);
              }
              expect(game.fittingTile, isNull);
              if (game.isLast) break;
              game.nextWord();
            }
          }
        }
      }
    });

    test('Nepali words use only letters from the chart', () {
      final letters = {
        for (final item in Catalog.setsFor(
          LearningCategory.nepaliLetters,
          LearningLevel.ukg,
        ).expand((set) => set.items))
          (item.visual as LetterVisual).letter,
      };
      for (final level in LearningLevel.values) {
        for (final word in spellWords(AppLanguage.nepali, level)) {
          expect(letters, containsAll(word.word.split('')), reason: word.word);
        }
      }
    });

    testWidgets('mistakes cost nothing, then a hint helps', (tester) async {
      useScreen(tester, const Size(375, 812));
      final app = Harness();
      await tester.pumpWidget(
        app.wrap(
          const MaterialApp(
            home: SpellScreen(
              progressId: ActivityIds.spellEnglish,
              title: 'ABC',
              color: Colors.teal,
              words: [(word: 'CAT', picture: '🐈')],
              extraLetters: 0,
              language: AppLanguage.english,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The word comes after the pop of a new question.
      await tester.pump(const Duration(milliseconds: 200));
      Finder tile(String letter) => find.bySemanticsLabel(letter);
      expect(app.audio.spoken.last.$1, 'cat');

      await tapOn(tester, tile('T'));
      await tapOn(tester, tile('A'));
      expect(app.audio.effects.where((e) => e == SoundEffect.wrong).length, 2);
      expect(app.progress.value.stars, 0);
      final hints = tester.widgetList<Beckon>(find.byType(Beckon));
      expect(hints.where((hint) => hint.active), hasLength(1));

      for (final letter in ['C', 'A', 'T']) {
        await tapOn(tester, tile(letter));
      }
      expect(app.progress.value.stars, 1);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byType(FinishedView), findsOneWidget);
    });
  });

  group('Build a Word by dragging', () {
    Future<Harness> open(WidgetTester tester, {int? gaps}) async {
      useScreen(tester, const Size(375, 812));
      final app = Harness();
      await tester.pumpWidget(
        app.wrap(
          MaterialApp(
            home: SpellScreen(
              progressId: ActivityIds.spellEnglish,
              title: 'ABC',
              color: Colors.teal,
              words: const [(word: 'CAT', picture: '🐈')],
              gaps: gaps,
              extraLetters: gaps == null ? 0 : 2,
              language: AppLanguage.english,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return app;
    }

    Future<void> drag(WidgetTester tester, Finder from, Offset to) async {
      final start = tester.getCenter(from);
      final finger = await tester.startGesture(start);
      for (var i = 1; i <= 8; i++) {
        await finger.moveTo(Offset.lerp(start, to, i / 8)!);
        await tester.pump(const Duration(milliseconds: 20));
      }
      await finger.up();
      await tester.pumpAndSettle();
    }

    Offset slot(WidgetTester tester, int i) =>
        tester.getCenter(find.byKey(ValueKey('slot_$i')));

    testWidgets('letters go in any order, each where it belongs', (
      tester,
    ) async {
      final app = await open(tester);
      int count(SoundEffect effect) =>
          app.audio.effects.where((e) => e == effect).length;

      // Let go over nothing, and in the wrong place.
      await drag(
        tester,
        find.bySemanticsLabel('T'),
        tester.getCenter(find.byKey(const ValueKey('spellPicture'))),
      );
      expect(count(SoundEffect.wrong), 0);
      await drag(tester, find.bySemanticsLabel('T'), slot(tester, 0));
      expect(count(SoundEffect.wrong), 1);
      expect(find.bySemanticsLabel('T'), findsOneWidget);

      await drag(tester, find.bySemanticsLabel('T'), slot(tester, 2));
      expect(count(SoundEffect.drop), 1);
      expect(app.audio.spoken.last.$1, 'T');
      expect(find.bySemanticsLabel('T'), findsNothing);
      await drag(tester, find.bySemanticsLabel('C'), slot(tester, 0));
      expect(app.progress.value.stars, 0);
      await drag(tester, find.bySemanticsLabel('A'), slot(tester, 1));
      expect(app.progress.value.stars, 1);
    });

    testWidgets('the youngest find the one missing letter', (tester) async {
      final app = await open(tester, gaps: 1);
      final missing = [
        for (final letter in ['C', 'A', 'T'])
          if (find.bySemanticsLabel(letter).evaluate().isNotEmpty) letter,
      ];
      expect(missing, hasLength(1));
      await drag(
        tester,
        find.bySemanticsLabel(missing.single),
        slot(tester, 'CAT'.indexOf(missing.single)),
      );
      expect(app.progress.value.stars, 1);
    });

    testWidgets('the friends hop when they are touched', (tester) async {
      final app = await open(tester);
      await tester.tap(find.byKey(const ValueKey('girl')));
      await tester.pump(const Duration(milliseconds: 250));
      expect(app.audio.effects, contains(SoundEffect.boing));
      await tester.pumpAndSettle();
    });
  });

  group('Balloon Pop', () {
    testWidgets('the right balloon bursts and the last one earns a star', (
      tester,
    ) async {
      useScreen(tester, const Size(375, 812));
      final app = Harness();
      final items = [
        for (final n in [1, 2, 3])
          LearningItem(
            id: 'n$n',
            english: '$n',
            nepali: '$n',
            visual: NumberVisual(n),
          ),
      ];
      await tester.pumpWidget(
        app.wrap(
          MaterialApp(
            home: QuizScreen(
              progressId: ActivityIds.balloons,
              title: 'Pop',
              color: Colors.pink,
              pools: [items],
              choices: 3,
              language: AppLanguage.english,
              balloons: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Balloon), findsNWidgets(3));

      // A child who waits is shown the answer.
      bool hinted() =>
          tester.widgetList<Beckon>(find.byType(Beckon)).any((b) => b.active);
      expect(hinted(), isFalse);
      await tester.pump(hintAfter);
      expect(hinted(), isTrue);
      await tester.pumpAndSettle();

      for (var i = 0; i < 6; i++) {
        final answer = app.audio.spoken.last.$1;
        await tester.tap(
          find.byWidgetPredicate((w) => w is Balloon && w.label == answer),
        );
        await tester.pump(const Duration(milliseconds: 1300));
        await tester.pumpAndSettle();
      }
      expect(app.progress.value.isCompleted(ActivityIds.balloons), isTrue);
      expect(find.byType(FinishedView), findsOneWidget);
    });
  });

  group('Xylophone', () {
    test('tunes stay on the eight bars', () {
      for (final tune in Tune.values) {
        expect(tune.steps.every((step) => step >= 0 && step < 8), isTrue);
      }
    });

    for (final size in [const Size(375, 812), const Size(720, 360)]) {
      testWidgets('following the star plays the tune, $size', (tester) async {
        useScreen(tester, size);
        final app = Harness();
        await tester.pumpWidget(
          app.wrap(
            const MaterialApp(home: XylophoneScreen(color: Colors.teal)),
          ),
        );
        await tester.pumpAndSettle();
        expect(app.audio.musicLog.lastOrNull, isNull);

        // Free play is only play.
        await tapOn(tester, find.byKey(const ValueKey('bar_7')));
        expect(app.audio.effects, [SoundEffect.note8]);

        await tapOn(tester, find.byKey(const ValueKey('tune_twinkle')));
        await tapOn(tester, find.byKey(const ValueKey('bar_6')));
        for (final step in Tune.twinkle.steps) {
          expect(app.progress.value.stars, 0);
          await tester.tap(find.byKey(ValueKey('bar_$step')));
          await tester.pump(const Duration(milliseconds: 300));
        }
        expect(app.progress.value.isCompleted(ActivityIds.music), isTrue);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        expect(find.byType(FinishedView), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('My Garden', () {
    test('toys arrive one at a time, in order', () {
      final needed = [for (final toy in GardenToy.values) toy.stars];
      expect(needed, [...needed.toSet()]..sort());
      expect(GardenToy.ownedWith(0), isEmpty);
      expect(GardenToy.nextAfter(0), GardenToy.sunflower);
      expect(GardenToy.arrivingAt(4), GardenToy.ball);
      expect(GardenToy.arrivingAt(5), isNull);
      expect(GardenToy.ownedWith(500), GardenToy.values);
      expect(GardenToy.nextAfter(500), isNull);
    });

    test('a saved garden survives damage', () {
      final garden = const Garden()
          .withToy(GardenToy.cow, (x: 0.5, y: 0.5))
          .withToy(GardenToy.hen, (x: 7, y: -3));
      final again = Garden.fromMap(garden.toMap());
      expect(again.placed, garden.placed);
      expect(again.placed[GardenToy.hen], (x: 0.94, y: 0.08));
      expect(
        Garden.fromMap({
          'cow': [0.2, 0.3],
          'dragon': [0.2, 0.3],
          'hen': 'here',
          'goat': [9, 9],
        }).placed.keys,
        [GardenToy.cow],
      );
    });

    testWidgets('a toy is put down, moved, kept, and put away', (tester) async {
      useScreen(tester, const Size(375, 812));
      final app = Harness(
        child: const ChildProfile(
          nickname: '',
          avatar: '🐼',
          level: LearningLevel.nursery,
        ),
      );
      app.progress.value = _stars(2);
      await tester.pumpWidget(
        app.wrap(const MaterialApp(home: GardenScreen())),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tray_ball')), findsNothing);

      await tapOn(tester, find.byKey(const ValueKey('tray_butterfly')));
      expect(app.audio.effects.last, SoundEffect.boing);
      final toy = find.byKey(const ValueKey('toy_butterfly'));
      final before = app.garden.value.placed[GardenToy.butterfly]!;
      final from = tester.getCenter(toy);
      await tester.drag(toy, const Offset(90, -120));
      await tester.pumpAndSettle();
      // It stays exactly where the finger left it.
      final moved = tester.getCenter(toy) - from;
      expect(moved.dx, closeTo(90, 1));
      expect(moved.dy, closeTo(-120, 1));
      final after = app.garden.value.placed[GardenToy.butterfly]!;
      expect(after.x, greaterThan(before.x));
      expect(after.y, lessThan(before.y));

      await tester.drag(toy, const Offset(0, 700));
      await tester.pumpAndSettle();
      expect(app.garden.value.placed, isEmpty);
      expect(find.byKey(const ValueKey('tray_butterfly')), findsOneWidget);
    });

    testWidgets('a new toy is announced and leads to the garden', (
      tester,
    ) async {
      useScreen(tester, const Size(320, 568), 2);
      final app = Harness(
        child: const ChildProfile(
          nickname: '',
          avatar: '🐼',
          level: LearningLevel.nursery,
        ),
      );
      app.progress.value = _stars(30);
      await tester.pumpWidget(
        app.wrap(MaterialApp(home: FinishedView(onAgain: () {}))),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await tapOn(tester, find.byKey(const ValueKey('newToy')));
      expect(find.byType(GardenScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the garden opens from Home', (tester) async {
    useScreen(tester, const Size(375, 812));
    final app = Harness(
      child: const ChildProfile(
        nickname: '',
        avatar: '🐼',
        level: LearningLevel.nursery,
      ),
    );
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('मेरो बगैँचा'), 200);
    await tapOn(tester, find.text('मेरो बगैँचा'));
    expect(find.byType(GardenScreen), findsOneWidget);
  });
}
