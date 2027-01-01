import 'learning_level.dart';

enum LearningCategory {
  englishLetters,
  nepaliLetters,
  numbers,
  colors,
  shapes,
  animals,
  birds,
  fruits,
  vegetables,
  words,
}

enum ShapeKind {
  circle,
  square,
  triangle,
  rectangle,
  star,
  heart,
  oval,
  diamond,
  pentagon,
  hexagon,
}

/// What a card shows. Kept apart from the item so artwork can replace emoji
/// later without touching any screen.
sealed class ItemVisual {
  const ItemVisual();
}

class EmojiVisual extends ItemVisual {
  const EmojiVisual(this.emoji);
  final String emoji;
}

class ColorVisual extends ItemVisual {
  const ColorVisual(this.argb);
  final int argb;
}

class ShapeVisual extends ItemVisual {
  const ShapeVisual(this.shape);
  final ShapeKind shape;
}

/// A letter, with a picture of its example word when there is one.
class LetterVisual extends ItemVisual {
  const LetterVisual(this.letter, [this.example]);
  final String letter;
  final ItemVisual? example;
}

class NumberVisual extends ItemVisual {
  const NumberVisual(this.value);
  final int value;
}

class LearningItem {
  const LearningItem({
    required this.id,
    required this.english,
    required this.nepali,
    required this.visual,
    String? spokenEnglish,
    String? spokenNepali,
  }) : spokenEnglish = spokenEnglish ?? english,
       spokenNepali = spokenNepali ?? nepali;

  final String id;
  final String english;
  final String nepali;
  final ItemVisual visual;
  final String spokenEnglish;
  final String spokenNepali;
}

/// A short run of cards a small child can finish in one sitting.
class LearningSet {
  const LearningSet({
    required this.id,
    required this.category,
    required this.minLevel,
    required this.items,
  });

  final String id;
  final LearningCategory category;
  final LearningLevel minLevel;
  final List<LearningItem> items;
}
