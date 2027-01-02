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
    (word: 'BEE', picture: '🐝'),
    (word: 'ANT', picture: '🐜'),
    (word: 'HAT', picture: '👒'),
    (word: 'BAT', picture: '🦇'),
    (word: 'FOX', picture: '🦊'),
    (word: 'CUP', picture: '☕'),
    (word: 'BED', picture: '🛏️'),
    (word: 'CAR', picture: '🚗'),
    (word: 'OWL', picture: '🦉'),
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

/// Puts the letters of a few words where they belong. A wrong letter changes
/// nothing.
class SpellGame {
  SpellGame(
    List<SpellWord> all, {
    int words = 4,
    this.extraLetters = 0,
    this.gaps,
    Random? random,
  }) : _dice = random ?? Random(),
       _all = all {
    _words = ([...all]..shuffle(_dice)).take(words).toList();
    _deal();
  }

  final Random _dice;
  final List<SpellWord> _all;
  late final List<SpellWord> _words;

  /// Letters that do not belong.
  final int extraLetters;

  /// How many letters are missing from each word. Null is all of them.
  final int? gaps;
  int _index = 0;
  late List<String> tray;

  /// Which tile is in each place. Letters that were there from the start have
  /// no tile.
  final _placed = <int, int?>{};

  int get index => _index;
  int get length => _words.length;
  SpellWord get current => _words[_index];
  List<String> get letters => current.word.split('');
  bool isFilled(int slot) => _placed.containsKey(slot);
  bool isGiven(int slot) => isFilled(slot) && _placed[slot] == null;
  bool isUsed(int tile) => _placed.containsValue(tile);
  int? tileIn(int slot) => _placed[slot];
  bool get wordDone => nextSlot == null;
  bool get isLast => _index == _words.length - 1;

  /// The first empty place.
  int? get nextSlot {
    for (var slot = 0; slot < letters.length; slot++) {
      if (!isFilled(slot)) return slot;
    }
    return null;
  }

  /// A tile that fits the first empty place, for a hint.
  int? get fittingTile {
    final slot = nextSlot;
    if (slot == null) return null;
    for (final (i, letter) in tray.indexed) {
      if (!isUsed(i) && letter == letters[slot]) return i;
    }
    return null;
  }

  /// Puts [tile] in [slot], or in the first empty place.
  bool place(int tile, [int? slot]) {
    slot ??= nextSlot;
    if (slot == null ||
        isFilled(slot) ||
        isUsed(tile) ||
        tray[tile] != letters[slot]) {
      return false;
    }
    _placed[slot] = tile;
    return true;
  }

  void nextWord() {
    _index++;
    _deal();
  }

  void _deal() {
    _placed.clear();
    final order = [for (var i = 0; i < letters.length; i++) i]..shuffle(_dice);
    final missing = order.take(gaps ?? letters.length).toList()..sort();
    for (final slot in order) {
      if (!missing.contains(slot)) _placed[slot] = null;
    }
    final others = {
      for (final other in _all) ...other.word.split(''),
    }.difference(letters.toSet()).toList()..shuffle(_dice);
    final wanted = [for (final slot in missing) letters[slot]];
    tray = [...wanted, ...others.take(extraLetters)]..shuffle(_dice);
    // Already in order would leave nothing to work out.
    if (tray.length > 1 && tray.join() == current.word) {
      tray = tray.reversed.toList();
    }
  }
}
