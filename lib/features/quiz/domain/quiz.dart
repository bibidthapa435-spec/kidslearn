import 'dart:math';

import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';

/// One question: which of [choices] is [answer]?
class QuizRound {
  const QuizRound(this.answer, this.choices);

  final LearningItem answer;
  final List<LearningItem> choices;
}

int choicesFor(LearningLevel level) => switch (level) {
  LearningLevel.nursery => 2,
  LearningLevel.lkg => 3,
  LearningLevel.ukg => 4,
};

/// What a child sees. Two items with the same key look identical.
String pictureKey(ItemVisual visual) => switch (visual) {
  EmojiVisual(:final emoji) => emoji,
  ColorVisual(:final argb) => 'colour $argb',
  ShapeVisual(:final shape) => 'shape ${shape.name}',
  LetterVisual(:final letter) => 'letter $letter',
  NumberVisual(:final value) => 'number $value',
};

/// Builds rounds from [pools]. All choices in a round come from one pool, so
/// a colour is never compared with an animal, and no two look alike.
List<QuizRound> buildQuiz(
  List<List<LearningItem>> pools, {
  required int choices,
  int rounds = 6,
  Random? random,
}) {
  final dice = random ?? Random();
  final usable = [
    for (final pool in pools)
      if (_distinct(pool).length >= choices) _distinct(pool),
  ];
  if (usable.isEmpty) return const [];
  final asked = <String>{};
  final quiz = <QuizRound>[];
  for (var i = 0; i < rounds; i++) {
    final pool = usable[dice.nextInt(usable.length)];
    final fresh = pool.where((item) => !asked.contains(item.id)).toList();
    final from = fresh.isEmpty ? pool : fresh;
    final answer = from[dice.nextInt(from.length)];
    asked.add(answer.id);
    final others = pool.where((item) => item != answer).toList()..shuffle(dice);
    quiz.add(
      QuizRound(answer, [answer, ...others.take(choices - 1)]..shuffle(dice)),
    );
  }
  return quiz;
}

List<LearningItem> _distinct(List<LearningItem> pool) {
  final pictures = <String>{};
  final names = <String>{};
  return [
    for (final item in pool)
      if (pictures.add(pictureKey(item.visual)) && names.add(item.nepali)) item,
  ];
}
