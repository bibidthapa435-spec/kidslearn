import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/quiz/domain/quiz.dart';
import 'package:sano_sathi/features/quiz/presentation/quiz_screen.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

List<LearningItem> _items(LearningCategory category) => [
  for (final set in Catalog.setsFor(category, LearningLevel.ukg)) ...set.items,
];

void main() {
  test('choices include the answer once and never look alike', () {
    final pools = [
      _items(LearningCategory.colors),
      _items(LearningCategory.animals),
    ];
    for (var seed = 0; seed < 50; seed++) {
      final quiz = buildQuiz(pools, choices: 4, random: Random(seed));
      expect(quiz, hasLength(6));
      for (final round in quiz) {
        expect(round.choices.where((c) => c == round.answer), hasLength(1));
        expect(
          round.choices.map((c) => pictureKey(c.visual)).toSet(),
          hasLength(4),
        );
        expect(pools.any((pool) => round.choices.every(pool.contains)), isTrue);
      }
    }
  });

  test('too few pictures gives no rounds instead of failing', () {
    expect(
      buildQuiz([_items(LearningCategory.colors).take(1).toList()], choices: 2),
      isEmpty,
    );
  });

  testWidgets('a wrong pick costs nothing, and six right picks earn a star', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    await tester.pumpWidget(
      app.wrap(
        MaterialApp(
          home: QuizScreen(
            progressId: 'quiz',
            title: 'Quiz',
            color: Colors.teal,
            pools: [_items(LearningCategory.animals)],
            choices: 3,
            language: AppLanguage.english,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The word comes after the pop of a new question.
    await tester.pump(const Duration(milliseconds: 200));
    LearningItem asked() =>
        _items(LearningCategory.animals)
            .singleWhere((i) => i.spokenEnglish == app.audio.spoken.last.$1);

    final wrong = _items(LearningCategory.animals).firstWhere(
      (i) => i != asked() && find.byKey(ValueKey(i.id)).evaluate().isNotEmpty,
    );
    await tapOn(tester, find.byKey(ValueKey(wrong.id)));
    expect(find.text('फेरि प्रयास गर!'), findsOneWidget);
    expect(app.audio.effects, contains(SoundEffect.wrong));
    expect(app.progress.value.stars, 0);

    for (var i = 0; i < 6; i++) {
      await tester.tap(find.byKey(ValueKey(asked().id)));
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
    }
    expect(app.progress.value.stars, 1);
    expect(app.progress.value.completions, {'quiz': 1});
  });
}
