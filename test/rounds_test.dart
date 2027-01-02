import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/widgets/finished_view.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/features/activities/domain/face.dart';
import 'package:sano_sathi/features/activities/domain/montessori_activity.dart';
import 'package:sano_sathi/features/activities/presentation/choice_view.dart';
import 'package:sano_sathi/features/activities/presentation/montessori_options.dart';
import 'package:sano_sathi/features/activities/presentation/placement_view.dart';
import 'package:sano_sathi/features/activities/presentation/rounds_screen.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/activity.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/progress/domain/progress_report.dart';
import 'package:sano_sathi/features/quiz/presentation/quiz_screen.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

Future<Harness> _open(
  WidgetTester tester,
  MontessoriActivity activity,
  LearningLevel step, {
  AppLanguage language = AppLanguage.english,
}) async {
  final app = Harness(settings: AppSettings(language: language));
  await tester.pumpWidget(
    app.wrap(
      MaterialApp(
        key: UniqueKey(),
        home: RoundsScreen(
          activity: activity,
          step: step,
          title: 'A rather long title',
          color: Colors.teal,
          language: language,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  return app;
}

Finder _piece(int i) => find.byKey(ValueKey('piece_$i'));
Finder _target(int i) => find.byKey(ValueKey('target_$i'));

/// Solves the round on screen by touch.
Future<void> _solve(WidgetTester tester) async {
  final choice = find.byType(ChoiceView).evaluate().firstOrNull;
  if (choice != null) {
    final round = (choice.widget as ChoiceView).round;
    await tester.tap(find.byKey(ValueKey('choice_${round.answer}')));
  } else {
    final round = tester
        .widget<PlacementView>(find.byType(PlacementView))
        .round;
    for (final (i, piece) in round.pieces.indexed) {
      await tester.tap(_piece(i));
      await tester.pump();
      await tester.tap(_target(piece.target));
      await tester.pump();
    }
  }
  await tester.pump();
}

void main() {
  for (final (name, size, scale, language) in [
    ('phone', const Size(400, 850), 1.0, AppLanguage.english),
    ('small, large text', const Size(320, 568), 2.0, AppLanguage.nepali),
    ('landscape', const Size(720, 360), 1.0, AppLanguage.english),
    ('tablet', const Size(1280, 800), 1.0, AppLanguage.nepali),
  ]) {
    for (final group in ActivityGroup.values) {
      testWidgets('every ${group.name} step can be finished: $name', (
        tester,
      ) async {
        useScreen(tester, size, scale);
        for (final activity in MontessoriActivity.values) {
          if (activity.group != group ||
              activity == MontessoriActivity.mathsNumber) {
            continue;
          }
          for (final step in activity.steps) {
            final app = await _open(tester, activity, step, language: language);
            expect(tester.takeException(), isNull, reason: activity.name);
            for (
              var i = 0;
              i < 10 && find.byType(FinishedView).evaluate().isEmpty;
              i++
            ) {
              expect(app.progress.load().stars, 0);
              await _solve(tester);
              expect(tester.takeException(), isNull, reason: activity.name);
              await tester.pump(const Duration(milliseconds: 2100));
              await tester.pump(const Duration(seconds: 1));
            }
            expect(find.byType(FinishedView), findsOneWidget);
            expect(app.progress.load().completions, {activity.idFor(step): 1});
          }
        }
      });
    }
  }

  testWidgets('a wrong answer costs nothing and the right name is spoken', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = await _open(
      tester,
      MontessoriActivity.mathsCount,
      LearningLevel.nursery,
    );
    expect(app.audio.spoken.last.$1, 'How many?');
    final round = tester.widget<ChoiceView>(find.byType(ChoiceView)).round;
    await tester.tap(find.byKey(ValueKey('choice_${1 - round.answer}')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Try again!'), findsOneWidget);
    expect(app.audio.effects.last, SoundEffect.wrong);
    await _solve(tester);
    expect(find.text('Great job!'), findsOneWidget);
    // The bubble of the touch comes first.
    await tester.pump(SoundEffect.select.length);
    expect(app.audio.effects.last, SoundEffect.correct);
    // The chime comes first.
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      app.audio.spoken.last.$1,
      (round.choices[round.answer] as NumeralFace).label.english,
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('groups that are compared show their objects at one size', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    for (final activity in [
      MontessoriActivity.mathsCompare,
      MontessoriActivity.mathsAdd,
    ]) {
      await _open(tester, activity, LearningLevel.lkg);
      for (var i = 0; i < 5; i++) {
        final round = tester.widget<ChoiceView>(find.byType(ChoiceView)).round;
        final emoji = switch (round.prompt) {
          CompareFace(:final emoji) || SumFace(:final emoji) => emoji,
          _ => throw StateError('no groups'),
        };
        final heights = {
          for (final e in find.text(emoji).evaluate())
            tester.getRect(find.byWidget(e.widget)).height.round(),
        };
        expect(heights, hasLength(1), reason: activity.name);
        await _solve(tester);
        await tester.pump(const Duration(milliseconds: 2100));
        await tester.pump(const Duration(seconds: 1));
      }
    }
  });

  testWidgets('pieces can be dragged, and a wrong basket gives them back', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    await _open(tester, MontessoriActivity.sortKind, LearningLevel.nursery);
    final round = tester
        .widget<PlacementView>(find.byType(PlacementView))
        .round;
    Future<void> drag(int target) async {
      final gesture = await tester.startGesture(tester.getCenter(_piece(0)));
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      await gesture.moveTo(tester.getCenter(_target(target)));
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
    }

    await drag(1 - round.pieces[0].target);
    expect(_piece(0), findsOneWidget);
    expect(find.text('Try again!'), findsOneWidget);
    await drag(round.pieces[0].target);
    expect(_piece(0), findsNothing);
  });

  testWidgets('leaving right after the last answer keeps the star', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = await _open(
      tester,
      MontessoriActivity.puzzleShape,
      LearningLevel.nursery,
    );
    for (var i = 0; i < 3; i++) {
      if (i > 0) await tester.pump(const Duration(milliseconds: 2100));
      await _solve(tester);
    }
    await tester.pumpWidget(const SizedBox());
    expect(app.progress.load().stars, 1);
  });

  testWidgets('Nursery opens activities directly and has no patterns', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 2400));
    final app = Harness(
      child: const ChildProfile(
        nickname: '',
        avatar: '🐼',
        level: LearningLevel.nursery,
      ),
      settings: const AppSettings(language: AppLanguage.english),
    );
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(HomeSection.patterns)), findsNothing);
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.maths)));
    expect(
      find.byKey(const ValueKey(MontessoriActivity.mathsAdd)),
      findsNothing,
    );
    await tapOn(
      tester,
      find.byKey(const ValueKey(MontessoriActivity.mathsNumber)),
    );
    expect(find.byType(QuizScreen), findsOneWidget);
  });

  testWidgets('older classes choose a step, and finished steps have a star', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 2400));
    final app = Harness(
      child: const ChildProfile(
        nickname: '',
        avatar: '🐼',
        level: LearningLevel.ukg,
      ),
      settings: const AppSettings(language: AppLanguage.english),
    );
    await app.progress.save(
      const LearningProgress().withCompleted('maths_count_lkg', DateTime(2027)),
    );
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.maths)));
    await tapOn(
      tester,
      find.byKey(const ValueKey(MontessoriActivity.mathsCount)),
    );
    expect(find.byType(StepsScreen), findsOneWidget);
    for (final step in LearningLevel.values) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey('maths_count_${step.name}')),
          matching: find.byIcon(Icons.star_rounded),
        ),
        step == LearningLevel.lkg ? findsOneWidget : findsNothing,
      );
    }
    await tapOn(tester, find.byKey(const ValueKey('maths_count_ukg')));
    expect(
      tester.widget<RoundsScreen>(find.byType(RoundsScreen)).step,
      LearningLevel.ukg,
    );
  });

  test('the dashboard counts every step under its subject and class', () {
    final activities = buildActivities(Catalog.sets);
    final steps = activities.whereType<MontessoriStep>();
    expect(steps.map((a) => a.id).toSet(), {
      for (final a in MontessoriActivity.values)
        for (final step in a.steps) a.idFor(step),
    });
    ProgressReport report(LearningLevel level) => ProgressReport(
      progress: const LearningProgress()
          .withCompleted('sort_color_nursery', DateTime(2027))
          .withCompleted('sort_color_lkg', DateTime(2027)),
      activities: activities,
      level: level,
      now: DateTime(2027),
    );
    final nursery = report(LearningLevel.nursery);
    expect(nursery.areas.containsKey(ActivityArea.patterns), isFalse);
    final sorting = nursery.areas[ActivityArea.sorting]!;
    expect((sorting.done, sorting.total), (1, 4));
    final lkg = report(LearningLevel.lkg);
    final more = lkg.areas[ActivityArea.sorting]!;
    expect((more.done, more.total), (2, 8));
    expect(lkg.levels[LearningLevel.lkg]!.done, 1);
  });
}
