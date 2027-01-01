import 'face.dart';

/// One question or task. Mistakes never end it; only solving it does.
sealed class ActivityRound {
  const ActivityRound(this.instruction);

  /// Said aloud and written small.
  final Say instruction;
}

/// Which of [choices] answers [prompt]?
class ChoiceRound extends ActivityRound {
  const ChoiceRound(
    super.instruction, {
    required this.prompt,
    required this.choices,
    required this.answer,
  });

  final Face prompt;
  final List<Face> choices;
  final int answer;
}

/// Something to move, and the place where it belongs.
class Piece {
  const Piece(this.face, this.target);
  final Face face;
  final int target;
}

/// Move every piece to its place.
class PlacementRound extends ActivityRound {
  const PlacementRound(
    super.instruction, {
    required this.targets,
    required this.pieces,
    this.boardColumns,
  });

  final List<Face> targets;
  final List<Piece> pieces;

  /// Set when the targets form one picture. Otherwise they stand apart.
  final int? boardColumns;

  /// Baskets collect many pieces. In a puzzle each place takes one.
  bool get isPuzzle => targets.length == pieces.length;
}

/// The state of one [PlacementRound].
class PlacementGame {
  PlacementGame(this.round);

  final PlacementRound round;
  final _placed = <int>{};

  bool isPlaced(int piece) => _placed.contains(piece);
  bool get isDone => _placed.length == round.pieces.length;

  List<Face> piecesIn(int target) => [
    for (final piece in _placed)
      if (round.pieces[piece].target == target) round.pieces[piece].face,
  ];

  /// Whether the piece belongs there. A wrong place changes nothing.
  bool place(int piece, int target) {
    if (isPlaced(piece) || round.pieces[piece].target != target) return false;
    _placed.add(piece);
    return true;
  }
}
