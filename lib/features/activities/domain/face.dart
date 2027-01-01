import '../../content/domain/learning_item.dart';
import '../../settings/domain/app_settings.dart';

/// A short text in both languages.
class Say {
  const Say(this.nepali, this.english);

  Say.item(LearningItem item) : this(item.nepali, item.english);

  final String nepali;
  final String english;

  String of(AppLanguage language) =>
      language == AppLanguage.nepali ? nepali : english;
}

enum HomeKind { nest, kennel, cowshed, hive, den, pond, web }

/// What a question, a choice or a movable piece looks like. [label] names it
/// for speech and for screen readers.
sealed class Face {
  const Face(this.label);
  final Say label;
}

/// Any picture, colour or shape.
class PictureFace extends Face {
  const PictureFace(super.label, this.visual, {this.scale = 1});

  PictureFace.item(LearningItem item, {double scale = 1})
    : this(Say.item(item), item.visual, scale: scale);

  final ItemVisual visual;

  /// Share of the space it fills, for big and small things.
  final double scale;
}

class ShadowFace extends Face {
  const ShadowFace(super.label, this.emoji);
  final String emoji;
}

class ColorShapeFace extends Face {
  const ColorShapeFace(
    super.label,
    this.shape,
    this.argb, {
    this.outline = false,
  });

  final ShapeKind shape;
  final int argb;

  /// An empty hole of this shape, waiting for its piece.
  final bool outline;
}

class HomeFace extends Face {
  const HomeFace(super.label, this.kind);
  final HomeKind kind;
}

/// Letters or signs such as ">".
class TextFace extends Face {
  const TextFace(super.label, this.text);
  final String text;
}

class NumeralFace extends Face {
  const NumeralFace(super.label, this.value);
  final int value;
}

/// Objects to count. Above ten they are beads in bars of ten.
class QuantityFace extends Face {
  const QuantityFace(super.label, this.count, this.emoji);
  final int count;
  final String emoji;
}

/// Two groups put together, or some of one group taken away.
class SumFace extends Face {
  const SumFace(
    super.label,
    this.left,
    this.right,
    this.emoji, {
    required this.subtract,
  });

  final int left;
  final int right;
  final String emoji;
  final bool subtract;
}

/// Two groups with a gap between them for a sign.
class CompareFace extends Face {
  const CompareFace(super.label, this.left, this.right, this.emoji);
  final int left;
  final int right;
  final String emoji;
}

/// A repeating row with one place left empty.
class SequenceFace extends Face {
  const SequenceFace(super.label, this.cells, this.missing);
  final List<Face> cells;
  final int missing;
}

/// One rectangle of a picture cut into [rows] by [columns].
class PuzzlePieceFace extends Face {
  const PuzzlePieceFace(
    super.label, {
    required this.emoji,
    required this.rows,
    required this.columns,
    required this.index,
    this.hint = 1,
  });

  final String emoji;
  final int rows;
  final int columns;
  final int index;

  /// How strongly it shows: faint on the empty board, 1 for a piece.
  final double hint;
}
