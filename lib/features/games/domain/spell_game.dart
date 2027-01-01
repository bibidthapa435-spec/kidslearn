import 'dart:math';

import '../../content/domain/learning_level.dart';
import '../../settings/domain/app_settings.dart';

typedef SpellWord = ({String word, String picture});

/// Short words whose letters are all said as they are written. The Nepali ones
/// have no vowel signs, so every letter is one from the chart.
const _short = {
  AppLanguage.english: [
    (word: 'CAT', picture: '🐈'),
    (word: 'DOG', picture: '🐕'),
    (word: 'SUN', picture: '☀️'),
    (word: 'BUS', picture: '🚌'),
    (word: 'COW', picture: '🐄'),
    (word: 'PIG', picture: '🐖'),
    (word: 'HEN', picture: '🐔'),
    (word: 'BOX', picture: '📦'),
    (word: 'KEY', picture: '🔑'),
    (word: 'EGG', picture: '🥚'),
  ],
  AppLanguage.nepali: [
    (word: 'घर', picture: '🏠'),
    (word: 'बस', picture: '🚌'),
    (word: 'फल', picture: '🍎'),
    (word: 'बल', picture: '⚽'),
    (word: 'नल', picture: '🚰'),
  ],
};

const _longer = {
  AppLanguage.english: [
    (word: 'FISH', picture: '🐟'),
    (word: 'LION', picture: '🦁'),
    (word: 'MOON', picture: '🌙'),
    (word: 'STAR', picture: '⭐'),
    (word: 'TREE', picture: '🌳'),
    (word: 'DUCK', picture: '🦆'),
    (word: 'FROG', picture: '🐸'),
    (word: 'BOOK', picture: '📕'),
    (word: 'MILK', picture: '🥛'),
    (word: 'SHIP', picture: '🚢'),
  ],
  AppLanguage.nepali: [
    (word: 'कलम', picture: '🖊️'),
    (word: 'महल', picture: '🏰'),
    (word: 'सडक', picture: '🛣️'),
    (word: 'शहर', picture: '🏙️'),
  ],
};

List<SpellWord> spellWords(AppLanguage language, LearningLevel level) =>
    (level == LearningLevel.ukg ? _longer : _short)[language]!;

/// Puts the letters of a few words in order. A wrong letter changes nothing.
class SpellGame {
  SpellGame(
    List<SpellWord> all, {
    int words = 4,
    this.extraLetters = 0,
    Random? random,
  }) : _dice = random ?? Random(),
       _all = all {
    _words = ([...all]..shuffle(_dice)).take(words).toList();
    _deal();
  }

  final Random _dice;
  final List<SpellWord> _all;
  late final List<SpellWord> _words;

  /// Letters that do not belong, for older children.
  final int extraLetters;
  int _index = 0;
  late List<String> tray;
  final used = <int>{};

  int get index => _index;
  int get length => _words.length;
  SpellWord get current => _words[_index];
  List<String> get letters => current.word.split('');
  int get filled => used.length;
  bool get wordDone => filled == letters.length;
  bool get isLast => _index == _words.length - 1;

  /// A tile that fits now, for a hint.
  int? get fittingTile {
    if (wordDone) return null;
    for (final (i, letter) in tray.indexed) {
      if (!used.contains(i) && letter == letters[filled]) return i;
    }
    return null;
  }

  bool place(int tile) {
    if (wordDone || used.contains(tile) || tray[tile] != letters[filled]) {
      return false;
    }
    used.add(tile);
    return true;
  }

  void nextWord() {
    _index++;
    _deal();
  }

  void _deal() {
    used.clear();
    final others = {
      for (final other in _all) ...other.word.split(''),
    }.difference(letters.toSet()).toList()..shuffle(_dice);
    tray = [...letters, ...others.take(extraLetters)]..shuffle(_dice);
    // Already in order would leave nothing to work out.
    if (tray.join() == current.word) tray = tray.reversed.toList();
  }
}
