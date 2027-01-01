import 'dart:math';

import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';

enum Flip { ignored, first, match, mismatch }

int memoryPairsFor(LearningLevel level) => switch (level) {
  LearningLevel.nursery => 2,
  LearningLevel.lkg => 4,
  LearningLevel.ukg => 6,
};

/// The rules of Memory Match. A miss only turns the cards back over.
class MemoryGame {
  MemoryGame(List<LearningItem> items, {required int pairs, Random? random})
    : cards = _deal(items, pairs, random ?? Random());

  final List<LearningItem> cards;
  final _open = <int>[];
  final _matched = <int>{};

  bool isFaceUp(int index) => _open.contains(index) || _matched.contains(index);
  bool isMatched(int index) => _matched.contains(index);
  bool get isFinished => _matched.length == cards.length;

  Flip flip(int index) {
    // Two open cards are a miss waiting for [hideMiss].
    if (_open.length == 2 || isFaceUp(index)) return Flip.ignored;
    _open.add(index);
    if (_open.length == 1) return Flip.first;
    if (cards[_open[0]] != cards[_open[1]]) return Flip.mismatch;
    _matched.addAll(_open);
    _open.clear();
    return Flip.match;
  }

  void hideMiss() {
    if (_open.length == 2) _open.clear();
  }

  static List<LearningItem> _deal(
    List<LearningItem> items,
    int pairs,
    Random random,
  ) {
    final chosen = ([...items]..shuffle(random)).take(pairs);
    return [...chosen, ...chosen]..shuffle(random);
  }
}
