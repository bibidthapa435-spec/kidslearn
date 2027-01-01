import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/l10n/strings.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/widgets/celebration.dart';
import 'package:sano_sathi/core/widgets/finished_view.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/play_next_card.dart';
import 'package:sano_sathi/features/learning/presentation/card_set_screen.dart';
import 'package:sano_sathi/features/learning/presentation/letter_chart_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/activity.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/progress/domain/next_activity.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

ChildProfile _child(LearningLevel level) =>
    ChildProfile(nickname: '', avatar: '🐼', level: level);

void main() {
  final activities = buildActivities(Catalog.sets);
  final now = DateTime(2027, 1, 2, 10);

  test('the suggestion is new, for the class, and changes subject', () {
    for (final level in LearningLevel.values) {
      var progress = const LearningProgress();
      ActivityArea? last;
      for (var i = 0; i < 12; i++) {
        final next = nextActivity(activities, progress, level);
        expect(next.minLevel, level);
        expect(next.area, isNot(last));
        expect(progress.isCompleted(next.id), isFalse);
        last = next.area;
        progress = progress.withCompleted(next.id, now);
      }
    }
  });

  test('there is always a suggestion, even when everything is finished', () {
    final all = LearningProgress(
      completions: {for (final a in activities) a.id: 1},
    );
    expect(nextActivity(activities, all, LearningLevel.ukg), isNotNull);
  });

  testWidgets('every activity opens its own screen', (tester) async {
    useScreen(tester, const Size(400, 850));
    for (final level in LearningLevel.values) {
      final app = Harness(child: _child(level));
      late BuildContext context;
      await tester.pumpWidget(
        app.wrap(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      for (final activity in activities) {
        if (!level.includes(activity.minLevel)) continue;
        activityScreen(
          context,
          activity,
          level,
          const Strings(AppLanguage.nepali),
        );
      }
    }
  });

  for (final (name, size, scale) in [
    ('phone', const Size(375, 812), 1.0),
    ('small, large text', const Size(320, 568), 2.0),
  ]) {
    testWidgets('Play next opens an activity and fills a star: $name', (
      tester,
    ) async {
      useScreen(tester, size, scale);
      final app = Harness(child: _child(LearningLevel.nursery));
      await tester.pumpWidget(app.wrap(const SanoSathiApp()));
      await tester.pumpAndSettle();
      final stars = find.descendant(
        of: find.byType(PlayNextCard),
        matching: find.byIcon(Icons.star_rounded),
      );
      expect(stars, findsNothing);

      await tapOn(tester, find.byKey(const ValueKey('playNext')));
      expect(find.byType(CardSetScreen), findsOneWidget);
      while (find.byType(FinishedView).evaluate().isEmpty) {
        await tapOn(tester, find.byTooltip('अर्को'));
      }
      expect(find.byType(DancingFriend), findsOneWidget);
      await tapOn(tester, find.text('सकियो'));
      expect(stars, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the friend on Home says hello and dances', (tester) async {
    final app = Harness(child: _child(LearningLevel.nursery));
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byKey(const ValueKey('helloFriend')));
    expect(find.byType(DancingFriend), findsOneWidget);
    expect(
      app.audio.heard,
      containsAllInOrder([
        SoundEffect.boing,
        '${const Strings(AppLanguage.nepali).hello}!',
      ]),
    );
  });

  testWidgets('finishing is praised aloud after the star', (tester) async {
    final app = Harness(child: _child(LearningLevel.nursery));
    await tester.pumpWidget(
      app.wrap(MaterialApp(home: FinishedView(onAgain: () {}))),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(app.audio.heard, [
      SoundEffect.finish,
      SoundEffect.star,
      const Strings(AppLanguage.nepali).praises.first,
    ]);
  });

  testWidgets('the alphabet plays by itself until a letter is touched', (
    tester,
  ) async {
    useScreen(tester, const Size(375, 812));
    final app = Harness();
    await tester.pumpWidget(
      app.wrap(
        const MaterialApp(
          home: LetterChartScreen(category: LearningCategory.englishLetters),
        ),
      ),
    );
    await tester.pumpAndSettle();
    app.audio.spoken.clear();
    await tester.tap(find.byTooltip('सबै सुन'));
    for (var i = 0; i < 27; i++) {
      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(
      [for (final (text, _) in app.audio.spoken) text['This is '.length]]
          .join(),
      'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
    );
    expect(find.byTooltip('सबै सुन'), findsOneWidget);

    app.audio.spoken.clear();
    await tester.tap(find.byTooltip('सबै सुन'));
    for (var i = 0; i < 19; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.byKey(const ValueKey('letter_H')));
    await tester.pump(const Duration(seconds: 5));
    expect(app.audio.spoken.last.$1, startsWith('This is H.'));
    expect(app.audio.spoken.length, lessThanOrEqualTo(3));
  });
}
